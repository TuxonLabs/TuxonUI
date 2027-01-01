#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Unit tests for validate_foundation_tokens.py (FOUNDATION-TOKENS.md §5.5).

Each rule is tested with the valid production file and with a copy that
contains exactly one error. Run: python3 -B -m unittest test_validate_foundation_tokens
"""
import copy
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import validate_foundation_tokens as v  # noqa: E402

VALID = json.loads(v.DEFAULT_JSON.read_text(encoding="utf-8"))
DOC = v.DEFAULT_DOC.read_text(encoding="utf-8")


class Base(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)

    def run_on(self, data=None, raw=None, doc=DOC):
        j = Path(self.tmp.name) / "f.json"
        d = Path(self.tmp.name) / "F.md"
        j.write_text(raw if raw is not None else json.dumps(data), encoding="utf-8")
        d.write_text(doc, encoding="utf-8")
        out = io.StringIO()
        rc = v.run(j, d, out)
        return rc, out.getvalue()

    def mutate(self, fn):
        data = copy.deepcopy(VALID)
        fn(data)
        return self.run_on(data)

    def assertFails(self, fn, needle):
        rc, out = self.mutate(fn)
        self.assertEqual(rc, 1, out)
        self.assertIn(needle, out)


class TestValid(Base):
    def test_production_file_passes(self):
        out = io.StringIO()
        self.assertEqual(v.run(v.DEFAULT_JSON, v.DEFAULT_DOC, out), 0, out.getvalue())

    def test_production_copy_passes(self):
        rc, out = self.run_on(VALID)
        self.assertEqual(rc, 0, out)
        self.assertIn("34 tokens", out)


class TestInput(Base):
    def test_invalid_json(self):
        rc, out = self.run_on(raw="{")
        self.assertEqual(rc, 2)

    def test_duplicate_key(self):
        raw = json.dumps(VALID).replace('"xs": 4', '"xs": 4, "xs": 5')
        rc, out = self.run_on(raw=raw)
        self.assertEqual(rc, 2)
        self.assertIn("duplicate key 'xs'", out)


class TestStructure(Base):
    def test_missing_top_level(self):
        for k in ("name", "version", "status", "units", "foundation"):
            with self.subTest(k=k):
                self.assertFails(lambda d: d.pop(k), "missing")

    def test_unexpected_top_level(self):
        self.assertFails(lambda d: d.__setitem__("extra", 1), "unexpected top-level keys")

    def test_version_semver(self):
        self.assertFails(lambda d: d.__setitem__("version", "1.0"), "SemVer")

    def test_units(self):
        self.assertFails(lambda d: d["units"].__setitem__("length", "px"), "'units'")

    def test_unexpected_group(self):
        self.assertFails(lambda d: d["foundation"].__setitem__("shadow", {"sm": 1}), "unexpected group 'shadow'")

    def test_unexpected_key(self):
        self.assertFails(lambda d: d["foundation"]["space"].__setitem__("xxxl", 48), "unexpected key 'space.xxxl'")

    def test_key_format(self):
        self.assertFails(lambda d: d["foundation"]["space"].__setitem__("Big", 48), "not a valid property name")

    def test_missing_path(self):
        self.assertFails(lambda d: d["foundation"]["focus"].pop("gap"), "missing key 'focus.gap'")

    def test_missing_group(self):
        self.assertFails(lambda d: d["foundation"].pop("motion"), "missing group 'motion'")


class TestValues(Base):
    def test_positive_integer(self):
        for bad in (0, -4, 4.5, "4", True):
            with self.subTest(bad=bad):
                self.assertFails(lambda d: d["foundation"]["space"].__setitem__("xs", bad), "positive integer")

    def test_duration_positive(self):
        self.assertFails(lambda d: d["foundation"]["motion"].__setitem__("fast", 0), "motion.fast")

    def test_line_height_positive(self):
        self.assertFails(lambda d: d["foundation"]["typeLineHeight"].__setitem__("body", -20), "positive integer")

    def test_weight_range_and_step(self):
        for bad in (50, 950, 450, 400.0):
            with self.subTest(bad=bad):
                self.assertFails(lambda d: d["foundation"]["typeWeight"].__setitem__("body", bad), "steps of 100")

    def test_family(self):
        for bad in ("", "  ", 3):
            with self.subTest(bad=bad):
                self.assertFails(lambda d: d["foundation"]["type"].__setitem__("family", bad), "type.family")


class TestConsistency(Base):
    def test_space_ascending(self):
        self.assertFails(lambda d: d["foundation"]["space"].__setitem__("md", 8), "space: expected")

    def test_size_ascending(self):
        self.assertFails(lambda d: d["foundation"]["size"].__setitem__("large", 36), "size: expected")

    def test_size_icon_not_ordered(self):
        rc, out = self.mutate(lambda d: d["foundation"]["size"].__setitem__("icon", 48))
        self.assertNotIn("size: expected", out)  # icon is outside the ordering rule

    def test_radius_non_decreasing(self):
        self.assertFails(lambda d: d["foundation"]["radius"].__setitem__("card", 5), "radius: expected")
        rc, out = self.mutate(lambda d: d["foundation"]["radius"].__setitem__("card", 6))
        self.assertNotIn("radius: expected", out)  # equality is allowed

    def test_type_ascending(self):
        self.assertFails(lambda d: d["foundation"]["type"].__setitem__("heading", 18), "type: expected")

    def test_same_roles(self):
        self.assertFails(lambda d: d["foundation"]["typeWeight"].pop("title"), "missing key 'typeWeight.title'")
        self.assertFails(lambda d: d["foundation"]["typeLineHeight"].__setitem__("display", 40),
                         "unexpected key 'typeLineHeight.display'")

    def test_line_height_not_below_size(self):
        self.assertFails(lambda d: d["foundation"]["typeLineHeight"].__setitem__("title", 27),
                         "typeLineHeight.title (27) must be >= type.title (28)")


class TestDocs(Base):
    def test_value_differs_from_doc(self):
        def f(d):
            d["foundation"]["radius"]["card"] = 10
        rc, out = self.mutate(f)
        self.assertEqual(rc, 1)
        self.assertIn("radius.card = 12 in the table, 10 in the JSON", out)

    def test_doc_row_missing(self):
        doc = "\n".join(line for line in DOC.splitlines() if not line.startswith("| `border.width`"))
        rc, out = self.run_on(VALID, doc=doc)
        self.assertEqual(rc, 1)
        self.assertIn("border.width is in the JSON but not in the §4 table", out)

    def test_doc_family_differs(self):
        rc, out = self.run_on(VALID, doc=DOC.replace("| `type.family` | Selawik |", "| `type.family` | Noto Sans |"))
        self.assertEqual(rc, 1)
        self.assertIn("type.family", out)


if __name__ == "__main__":
    unittest.main()

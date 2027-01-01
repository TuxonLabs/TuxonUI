#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Unit tests for the two-stage token generator (tools/tokens).

Run: python3 -B -m unittest discover -s tools/tokens/tests
"""
import copy
import io
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
ROOT = TOOLS.parents[1]
sys.path.insert(0, str(TOOLS))

import generate_tokens  # noqa: E402
from tuxon_tokens import emit_cpp  # noqa: E402
from tuxon_tokens.model import TokenError, read_colors, read_foundation  # noqa: E402

COLORS = ROOT / "docs/design-language/color/tokens/tuxon-color-tokens-1.3.json"
COLORS_10 = ROOT / "docs/design-language/color/tokens/tuxon-color-tokens-1.0.json"
FOUNDATION = ROOT / "docs/design-language/foundation/tuxon-foundation-tokens-1.0.json"


def flat(node, path=()):
    for k, v in node.items():
        if isinstance(v, dict):
            yield from flat(v, path + (k,))
        else:
            yield path + (k,), v


class TestColorModel(unittest.TestCase):
    def test_all_42_tokens_both_themes(self):
        m = read_colors(COLORS)
        self.assertEqual(m.version, "1.3.0")
        self.assertEqual(len(m.tokens), 43)
        data = json.loads(COLORS.read_text(encoding="utf-8"))
        for theme in ("light", "dark"):
            src = dict(flat(data["themes"][theme]["colors"]))
            self.assertEqual(set(src), set(m.tokens))
            for p, v in src.items():
                self.assertEqual(m.tokens[p][theme], v)

    def test_incomplete_theme_rejected_d03(self):
        with self.assertRaises(TokenError) as cm:
            read_colors(COLORS_10)
        self.assertTrue(any("(D03)" in e for e in cm.exception.errors))

    def _with(self, fn):
        data = json.loads(COLORS.read_text(encoding="utf-8"))
        fn(data)
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8") as f:
            json.dump(data, f)
        self.addCleanup(Path(f.name).unlink)
        return f.name

    def test_bad_hex_rejected(self):
        p = self._with(lambda d: d["themes"]["dark"]["colors"]["text"].__setitem__("primary", "#FFF"))
        with self.assertRaises(TokenError):
            read_colors(p)

    def test_bad_key_rejected(self):
        p = self._with(lambda d: d["themes"]["light"]["colors"]["text"].__setitem__("Primary", "#000000"))
        with self.assertRaises(TokenError):
            read_colors(p)


class TestFoundationModel(unittest.TestCase):
    def test_values(self):
        m = read_foundation(FOUNDATION)
        self.assertEqual(len(m.tokens), 34)
        self.assertEqual(m.tokens[("type", "family")], "Selawik")
        self.assertEqual(m.tokens[("typeLineHeight", "title")], 36)
        self.assertEqual(m.tokens[("space", "md")], 12)


class TestCppEmitter(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        out = io.StringIO()
        emit_cpp.emit(read_colors(COLORS), read_foundation(FOUNDATION), out)
        cls.code = out.getvalue()

    def test_read_only(self):
        props = re.findall(r"Q_PROPERTY\(([^)]*)\)", self.code)
        self.assertTrue(props)
        for p in props:
            self.assertNotIn("WRITE", p)
            self.assertIn("FINAL", p)

    def test_semantic_paths(self):
        self.assertIn("class ColorGroup_border ", self.code)
        self.assertIn("Q_PROPERTY(QColor default READ default_ NOTIFY changed FINAL)", self.code)
        self.assertIn("class ColorGroup_state_selection ", self.code)
        self.assertIn("Q_PROPERTY(QString family READ family_ CONSTANT FINAL)", self.code)

    def test_table_matches_json(self):
        data = json.loads(COLORS.read_text(encoding="utf-8"))
        rows = dict((r[0], (r[1], r[2])) for r in re.findall(r'\{"([a-zA-Z.]+)", (0x[0-9A-F]{8})u, (0x[0-9A-F]{8})u\}',
                                                             self.code))
        self.assertEqual(len(rows), 43)
        for theme, idx in (("light", 0), ("dark", 1)):
            for p, v in flat(data["themes"][theme]["colors"]):
                h = v.lstrip("#").upper()
                self.assertEqual(rows[".".join(p)][idx], "0x" + (h if len(h) == 8 else "FF" + h))

    def test_count_constants(self):
        self.assertIn("kColorTokenCount = 43;", self.code)
        self.assertIn("kFoundationTokenCount = 34;", self.code)
        self.assertIn('kColorTokensVersion[] = "1.3.0"', self.code)

    def test_deterministic(self):
        out = io.StringIO()
        emit_cpp.emit(read_colors(COLORS), read_foundation(FOUNDATION), out)
        self.assertEqual(out.getvalue(), self.code)


class TestCli(unittest.TestCase):
    def test_failure_writes_nothing(self):
        with tempfile.TemporaryDirectory() as d:
            out = Path(d) / "gen.h"
            rc = generate_tokens.main(["--colors", str(COLORS_10), "--foundation", str(FOUNDATION),
                                       "--output", str(out)])
            self.assertEqual(rc, 1)
            self.assertFalse(out.exists())

    def test_success(self):
        with tempfile.TemporaryDirectory() as d:
            out = Path(d) / "gen.h"
            rc = generate_tokens.main(["--colors", str(COLORS), "--foundation", str(FOUNDATION),
                                       "--output", str(out)])
            self.assertEqual(rc, 0)
            self.assertIn("namespace TuxonUI::Tokens", out.read_text(encoding="utf-8"))

    def test_emitter_registry_is_extensible(self):
        self.assertEqual(sorted(generate_tokens.EMITTERS), ["cpp"])


if __name__ == "__main__":
    unittest.main()

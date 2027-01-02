#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Tests for validate_color_tokens.py (stdlib unittest, no dependencies).

Every test runs the validator as a subprocess against a temporary COPY of
docs/design-language/color/ (fixture). Production documents are never
modified; the suite verifies this by hashing them before and after.

Run:
  python3 -m unittest discover -s docs/design-language/color/tools -p 'test_*.py' -v
or
  python3 docs/design-language/color/tools/test_validate_color_tokens.py -v
"""
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
COLOR_DIR = TOOLS.parent
VALIDATOR = TOOLS / "validate_color_tokens.py"
JSON_REL = Path("tokens") / "tuxon-color-tokens-1.4.json"
PREVIOUS_REL = Path("tokens") / "tuxon-color-tokens-1.3.json"
P12_REL = Path("tokens") / "tuxon-color-tokens-1.2.json"
P11_REL = Path("tokens") / "tuxon-color-tokens-1.1.json"
LEGACY_REL = Path("tokens") / "tuxon-color-tokens-1.0.json"
# SHA-256 of the canonical semantic palette ("theme:token=HEX" lines, sorted),
# computed from the values approved by the Project Owner.
# This is a regression guard, NOT a second source of token definitions: the
# JSON stays the source of truth. Changing any colour requires a Project
# Owner decision; only then may a digest be updated.
# Version 1.0 (79 entries) is kept unchanged; its digest must never change.
APPROVED_PALETTE_SHA256 = "3cbdb655eb787af45c90c474cfc3d87ec8d370ae68358dbf519c3009b3740793"
APPROVED_PALETTE_SIZE = 79
# Version 1.1 (82 entries): 1.0 plus the three values of decision D-24.
APPROVED_PALETTE_11_SHA256 = "c6f158741270205284d2d5c219b3e42e12b9b5f6b09ac292a2670c2ee8e2ebb1"
APPROVED_PALETTE_11_SIZE = 82
# Version 1.2 (84 entries): 1.1 with the four state values changed and
# state.indicator added in both themes (decision D-25).
APPROVED_PALETTE_12_SHA256 = "bfdd01c4f8768377f37b199352555ac050d623392fe0f81ecf637e86289d4164"
APPROVED_PALETTE_12_SIZE = 84
# Version 1.3 (86 entries): 1.2 with the Dark accent.pressed changed and
# border.control added in both themes (decision D-26).
APPROVED_PALETTE_13_SHA256 = "4c5699e8e62d5466a27c34ed4d94a37b283159d7be29cc35d998c8ee2c94d20e"
APPROVED_PALETTE_13_SIZE = 86
# Version 1.4 (88 entries): 1.3 with surface.scrim added in both themes
# (decision D-27); no existing value changed.
APPROVED_PALETTE_14_SHA256 = "1005b45c3529177285e79b33bd8c30ee79d0f4a89c341c85b3abdd73c63c3c73"
APPROVED_PALETTE_14_SIZE = 88

SOURCES = ["COLOR-SYSTEM.md", "COLOR-TOKENS.md", "ADAPTIVE-GLASS.md",
           "COLOR-ACCESSIBILITY.md", str(JSON_REL), str(PREVIOUS_REL), str(P12_REL), str(P11_REL), str(LEGACY_REL)]


def digest():
    h = hashlib.sha256()
    for rel in SOURCES:
        h.update(rel.encode())
        h.update((COLOR_DIR / rel).read_bytes())
    return h.hexdigest()


class Fixture:
    """Temporary copy of the colour documentation sources."""

    def __init__(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="tuxon-color-test-")
        self.root = Path(self.tmp.name)
        (self.root / "tokens").mkdir()
        for rel in SOURCES:
            shutil.copyfile(COLOR_DIR / rel, self.root / rel)
        # tools are link targets of COLOR-SYSTEM.md
        (self.root / "tools").mkdir()
        for name in ("validate_color_tokens.py", "test_validate_color_tokens.py"):
            shutil.copyfile(TOOLS / name, self.root / "tools" / name)

    def close(self):
        self.tmp.cleanup()

    # JSON helpers
    def load(self):
        return json.loads((self.root / JSON_REL).read_text(encoding="utf-8"))

    def save(self, data):
        (self.root / JSON_REL).write_text(json.dumps(data, indent=2, ensure_ascii=False),
                                          encoding="utf-8")

    def edit_json(self, fn):
        d = self.load()
        fn(d)
        self.save(d)

    # text helpers
    def read(self, rel):
        return (self.root / rel).read_text(encoding="utf-8")

    def write(self, rel, text):
        (self.root / rel).write_text(text, encoding="utf-8")

    def replace(self, rel, old, new, count=1):
        text = self.read(rel)
        assert old in text, f"fixture setup: {old!r} not in {rel}"
        self.write(rel, text.replace(old, new, count))

    def run(self, *extra):
        p = subprocess.run([sys.executable, "-I", str(VALIDATOR), "--root", str(self.root), *extra],
                           capture_output=True, text=True, timeout=60)
        return p.returncode, p.stdout + p.stderr


class ValidatorTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.before = digest()

    @classmethod
    def tearDownClass(cls):
        assert digest() == cls.before, "production documentation was modified by tests"

    def setUp(self):
        self.fx = Fixture()

    def tearDown(self):
        self.fx.close()

    def assertFail(self, out, *needles):
        for n in needles:
            self.assertTrue(any(l.startswith("FAIL") and n in l for l in out.splitlines()),
                            f"expected FAIL containing {n!r}\n--- output ---\n{out}")

    def assertNoTraceback(self, out):
        self.assertNotIn("Traceback", out)

    # 1 ------------------------------------------------------------------
    def test_01_valid_dataset(self):
        code, out = self.fx.run()
        self.assertEqual(code, 0, out)
        self.assertIn("FAIL=0", out)
        self.assertIn("13 TBD ids", out)
        self.assertIn("4 closed in §6.1", out)
        self.assertIn("JSON tokens: light=44 dark=44", out)
        self.assertIn("PASS    [legacy]", out)
        self.assertIn("WARNING=0", out)

    def test_01b_real_repository_files(self):
        p = subprocess.run([sys.executable, "-I", str(VALIDATOR)], capture_output=True,
                           text=True, timeout=60)
        self.assertEqual(p.returncode, 0, p.stdout)

    def test_01c_matrix_output_still_available(self):
        code, out = self.fx.run("--matrix")
        self.assertEqual(code, 0, out)
        self.assertIn("| A text/surface | `text.primary` #17283A | `background.primary` #F4F8FC | 14.05:1", out)
        self.assertIn("glass.surface #D1182A40 composited", out)

    # 2 ------------------------------------------------------------------
    def test_02_invalid_json(self):
        text = self.fx.read(JSON_REL)
        self.fx.write(JSON_REL, text[: len(text) // 2])
        code, out = self.fx.run()
        self.assertEqual(code, 2, out)
        self.assertFail(out, "invalid JSON")
        self.assertNoTraceback(out)

    def test_02b_duplicate_json_key(self):
        self.fx.replace(JSON_REL, '"primary": "#F4F8FC",',
                        '"primary": "#F4F8FC",\n          "primary": "#F4F8FC",')
        code, out = self.fx.run()
        self.assertEqual(code, 2, out)
        self.assertFail(out, "duplicate JSON key 'primary'")

    def test_02c_wrong_type_section(self):
        self.fx.edit_json(lambda d: d.update(pending={"x": 1}))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "'pending' must be array")
        self.assertNoTraceback(out)

    def test_02d_missing_section(self):
        self.fx.edit_json(lambda d: d.pop("notation"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "missing required section 'notation'")

    # 3 ------------------------------------------------------------------
    def test_03_missing_required_token(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["text"].pop("secondary"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light text.secondary: missing in JSON")

    def test_03b_unexpected_token(self):
        # JSON has a value that the documentation marks as missing
        self.fx.replace("COLOR-TOKENS.md", "| `accent.strong` | `#185FA8` | `#65B4F5` |",
                        "| `accent.strong` | `#185FA8` | — (`TBD-C01`) |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "dark accent.strong: present in JSON")

    def test_03b2_token_not_in_docs(self):
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"]["accent"].update(extra="#185FA8"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "dark accent.extra: unexpected token")

    def test_03c_asymmetric_token_without_tbd_coverage(self):
        # TBD-C03 is closed (§6.1), so it can no longer cover a missing value
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["accent"].pop("pressed"))
        self.fx.replace("COLOR-TOKENS.md", "| `accent.pressed` | `#185FA8` |",
                        "| `accent.pressed` | — (`TBD-C03`) |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "accent.pressed: present only in dark")

    def test_03d_duplicate_token_row_in_docs(self):
        row = "| `text.primary` | `#17283A` | `#F3F7FC` | tekst podstawowy |"
        self.fx.replace("COLOR-TOKENS.md", row, row + "\n" + row)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "token 'text.primary' duplicated")

    # 4 ------------------------------------------------------------------
    def test_04_invalid_hex_length(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["accent"].update(primary="#2676D"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light accent.primary: '#2676D' has 5 digits")

    def test_04b_invalid_hex_characters(self):
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"]["border"].update(strong="#61799G"))
        code, out = self.fx.run()
        self.assertFail(out, "'#61799G' is not a HEX colour")
        self.assertEqual(code, 1, out)

    def test_04c_lowercase_hex(self):
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"]["text"].update(primary="#f3f7fc"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "must use uppercase")

    def test_04d_glass_requires_alpha_notation(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["glass"].update(surface="#FFFFFF"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "glass tokens and surface.scrim require #AARRGGBB")

    def test_04e_opaque_token_with_alpha(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["surface"].update(base="#FFFFFFFF"))
        code, out = self.fx.run()
        self.assertFail(out, "opaque tokens require #RRGGBB")

    def test_04f_non_string_value(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["surface"].update(base=None))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "value must be a HEX string or an object, got NoneType null")
        self.assertNoTraceback(out)

    # 5 ------------------------------------------------------------------
    def test_05_missing_required_group(self):
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"].pop("border"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "themes.dark.colors missing required group 'border'")
        self.assertNoTraceback(out)

    def test_05b_unexpected_group(self):
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"].update(extra={"a": "#000000"}))
        code, out = self.fx.run()
        self.assertFail(out, "unexpected group 'extra'")

    # 6 ------------------------------------------------------------------
    def test_06_missing_tbd_id(self):
        self.fx.edit_json(lambda d: d.update(pending=[e for e in d["pending"] if e["id"] != "TBD-M02"]))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-M02: in COLOR-SYSTEM.md §6 but missing in JSON pending")

    def test_06b_tbd_missing_in_docs_manifest(self):
        text = self.fx.read("COLOR-SYSTEM.md")
        text = re.sub(r"^\| `TBD-V01` \|.*\n", "", text, flags=re.M)
        self.fx.write("COLOR-SYSTEM.md", text)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-V01: in JSON pending but not in COLOR-SYSTEM.md §6")

    # 7 ------------------------------------------------------------------
    def test_07_extra_tbd_id(self):
        def add(d):
            e = dict(d["pending"][0])
            e["id"] = "TBD-X99"
            d["pending"].append(e)
        self.fx.edit_json(add)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-X99: in JSON pending but not in COLOR-SYSTEM.md §6")

    def test_07b_undefined_tbd_referenced_in_docs(self):
        self.fx.replace("ADAPTIVE-GLASS.md", "## 7. Reduced transparency",
                        "## 7. Reduced transparency\n\nZob. `TBD-Z01`.")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-Z01 is referenced but not defined")

    # 8 ------------------------------------------------------------------
    def test_08_duplicate_tbd_id_in_json(self):
        self.fx.edit_json(lambda d: d["pending"].append(
            dict([e for e in d["pending"] if e["id"] == "TBD-G01"][0])))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "JSON pending: TBD-G01 listed 2 times")

    def test_08b_duplicate_tbd_id_in_docs(self):
        text = self.fx.read("COLOR-SYSTEM.md")
        row = re.search(r"^\| `TBD-G01` \|.*$", text, re.M).group(0)
        self.fx.write("COLOR-SYSTEM.md", text.replace(row, row + "\n" + row, 1))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "COLOR-SYSTEM.md §6: TBD-G01 listed 2 times")

    def test_08c_tbd_title_and_status_must_mirror_docs(self):
        def edit(d):
            d["pending"][0]["title"] = "zmieniony opis"
            d["pending"][1]["status"] = "resolved"
        self.fx.edit_json(edit)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-A01: JSON title differs", "status 'resolved'")

    # 9 ------------------------------------------------------------------
    def test_09_docs_table_value_mismatch(self):
        self.fx.replace("COLOR-TOKENS.md", "| `surface.raised` | `#EAF1F8` |",
                        "| `surface.raised` | `#EAF1F9` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light surface.raised docs=#EAF1F9 json=#EAF1F8")

    def test_09b_glass_table_mismatch(self):
        self.fx.replace("ADAPTIVE-GLASS.md", "| `glass.border` | `#A6FFFFFF` |",
                        "| `glass.border` | `#A5FFFFFF` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light glass.border docs=#A5FFFFFF json=#A6FFFFFF")

    def test_09c_contrast_matrix_mismatch(self):
        self.fx.replace("COLOR-ACCESSIBILITY.md",
                        "`background.primary` #F4F8FC | 4.26:1 | 4.5:1 | FAIL",
                        "`background.primary` #F4F8FC | 4.26:1 | 4.5:1 | PASS")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "docs 4.26:1 PASS, calculated 4.26:1 FAIL")

    def test_09d_token_count_table_mismatch(self):
        self.fx.replace("COLOR-TOKENS.md", "| Dark Elegant | 41 | 3 | 44 |",
                        "| Dark Elegant | 38 | 2 | 40 |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "Dark Elegant counts (38, 2, 40)")

    def test_09e_prose_colours_are_not_tokens(self):
        # an analytical colour in running text must not be treated as a token
        self.fx.replace("ADAPTIVE-GLASS.md", "## 4. Kompozycja alfa",
                        "## 4. Kompozycja alfa\n\nPrzykład obliczeniowy: #123456 i #ABCDEF12.")
        code, out = self.fx.run()
        self.assertEqual(code, 0, out)

    # 10 — nested structure, dotted keys, path collisions -------------
    def test_10_nested_structure_has_no_collisions(self):
        code, out = self.fx.run()
        self.assertEqual(code, 0, out)
        self.assertIn("no dotted keys; no object/leaf collisions; 4 '.value' nodes", out)
        d = self.fx.load()
        for t in ("light", "dark"):
            status = d["themes"][t]["colors"]["status"]
            self.assertEqual(sorted(status["success"]), ["surface", "value"])
            self.assertIsInstance(d["themes"][t]["colors"]["state"]["selection"], dict)

    def test_10b_leaf_object_collision_rejected(self):
        # 'selection' as a colour leaf AND as an object -> duplicate key
        self.fx.replace(JSON_REL, '"selection": {', '"selection": "#D5E8FC",\n          "selection": {')
        code, out = self.fx.run()
        self.assertEqual(code, 2, out)
        self.assertFail(out, "duplicate JSON key 'selection'")

    def test_10c_invalid_token_key_syntax(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["text"].update({"Primary": "#17283A"}))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "invalid key syntax 'Primary'")

    def test_10d_dotted_key_rejected(self):
        def flatten_state(d):
            st = d["themes"]["dark"]["colors"]["state"]
            sel = st.pop("selection")
            st["selection.background"] = sel["background"]
            st["selection.foreground"] = sel["foreground"]
        self.fx.edit_json(flatten_state)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "key 'selection.background' contains '.'")

    def test_10e_old_flat_format_rejected(self):
        def old_status(d):
            st = d["themes"]["light"]["colors"]["status"]
            for k in list(st):
                node = st.pop(k)
                st[k] = node["value"]
                st[f"{k}.surface"] = node["surface"]
        self.fx.edit_json(old_status)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "key 'success.surface' contains '.'")

    def test_10f_value_must_be_leaf_and_not_under_group(self):
        def edit(d):
            d["themes"]["light"]["colors"]["status"]["success"]["value"] = {"x": "#176B3A"}
            d["themes"]["dark"]["colors"]["border"]["value"] = "#3A506A"
        self.fx.edit_json(edit)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "reserved key 'value' must be a colour leaf",
                        "'value' directly under a group")

    def test_10g_shape_mismatch_between_themes(self):
        def edit(d):
            node = d["themes"]["dark"]["colors"]["status"]["info"]
            d["themes"]["dark"]["colors"]["status"]["info"] = node["value"]
            d["themes"]["dark"]["colors"]["status"]["infosurface"] = node["surface"]
        self.fx.edit_json(edit)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "status.info: stored as 'status.info.value' in one theme")

    def test_10h_value_mapping_table_mismatch(self):
        self.fx.replace("COLOR-SYSTEM.md", "| `status.info` | `status.info.value` |\n", "")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "status.info: stored under '.value' in JSON but not listed")

    def test_10i_api_path_must_be_colour_leaf(self):
        self.fx.replace("COLOR-SYSTEM.md", "TuxonTheme.colors.status.error.value\n",
                        "TuxonTheme.colors.status.error\n")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TuxonTheme.colors.status.error is not a colour leaf")

    def test_10j_redundant_value_only_object_is_warning(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["text"].update(
            primary={"value": "#17283A"}))
        code, out = self.fx.run()
        self.assertIn("WARNING [paths]", out)
        self.assertIn("object holds only 'value'", out)

    # 13 — palette preservation ------------------------------------------
    @staticmethod
    def palette_lines(rel):
        d = json.loads((COLOR_DIR / rel).read_text(encoding="utf-8"))

        def walk(node, path, out):
            for k, v in node.items():
                p = f"{path}.{k}"
                if isinstance(v, dict):
                    walk(v, p, out)
                else:
                    out[path if k == "value" else p] = v

        lines = []
        for t in sorted(d["themes"]):
            flat = {}
            for g, node in d["themes"][t]["colors"].items():
                walk(node, g, flat)
            lines += [f"{t}:{k}={v}" for k, v in sorted(flat.items())]
        return lines

    def test_13_approved_palette_preserved(self):
        lines = self.palette_lines(LEGACY_REL)
        self.assertEqual(len(lines), APPROVED_PALETTE_SIZE)
        self.assertEqual(hashlib.sha256("\n".join(lines).encode()).hexdigest(),
                         APPROVED_PALETTE_SHA256,
                         "approved 1.0 palette changed — version 1.0 must stay unchanged")

    def test_13a_approved_palette_11(self):
        lines = self.palette_lines(P11_REL)
        self.assertEqual(len(lines), APPROVED_PALETTE_11_SIZE)
        self.assertEqual(hashlib.sha256("\n".join(lines).encode()).hexdigest(),
                         APPROVED_PALETTE_11_SHA256,
                         "approved 1.1 palette changed — requires a Project Owner decision")
        added = sorted(set(lines) - set(self.palette_lines(LEGACY_REL)))
        self.assertEqual(added, ["dark:accent.bright=#55A9EF", "dark:accent.strong=#65B4F5",
                                 "light:accent.pressed=#185FA8"])

    def test_13a2_approved_palette_12(self):
        lines = self.palette_lines(P12_REL)
        self.assertEqual(len(lines), APPROVED_PALETTE_12_SIZE)
        self.assertEqual(hashlib.sha256("\n".join(lines).encode()).hexdigest(),
                         APPROVED_PALETTE_12_SHA256,
                         "approved 1.2 palette changed — version 1.2 must stay unchanged")
        prev = set(self.palette_lines(P11_REL))
        self.assertEqual(sorted(set(lines) - prev),
                         ["dark:state.hover=#365979", "dark:state.indicator=#91CCFA",
                          "dark:state.pressed=#42668A", "light:state.hover=#C4DDF7",
                          "light:state.indicator=#185FA8", "light:state.pressed=#ACCEF0"])
        self.assertEqual(sorted(prev - set(lines)),
                         ["dark:state.hover=#29425F", "dark:state.pressed=#304B6A",
                          "light:state.hover=#E8F1FA", "light:state.pressed=#DCEAF8"])

    def test_13a3_approved_palette_13(self):
        lines = self.palette_lines(PREVIOUS_REL)
        self.assertEqual(len(lines), APPROVED_PALETTE_13_SIZE)
        self.assertEqual(hashlib.sha256("\n".join(lines).encode()).hexdigest(),
                         APPROVED_PALETTE_13_SHA256,
                         "approved 1.3 palette changed — version 1.3 must stay unchanged")
        prev = set(self.palette_lines(P12_REL))
        self.assertEqual(sorted(set(lines) - prev),
                         ["dark:accent.pressed=#2984EA", "dark:border.control=#748BA2",
                          "light:border.control=#6685A5"])
        self.assertEqual(sorted(prev - set(lines)), ["dark:accent.pressed=#2676D2"])

    def test_13a4_approved_palette_14(self):
        lines = self.palette_lines(JSON_REL)
        self.assertEqual(len(lines), APPROVED_PALETTE_14_SIZE)
        self.assertEqual(hashlib.sha256("\n".join(lines).encode()).hexdigest(),
                         APPROVED_PALETTE_14_SHA256,
                         "approved 1.4 palette changed — requires a Project Owner decision")
        prev = set(self.palette_lines(PREVIOUS_REL))
        # D-27 only adds surface.scrim = surface.backdrop with an opacity.
        self.assertEqual(sorted(set(lines) - prev),
                         ["dark:surface.scrim=#8F050B14", "light:surface.scrim=#6617283A"])
        self.assertEqual(sorted(prev - set(lines)), [])
        d = json.loads((COLOR_DIR / JSON_REL).read_text(encoding="utf-8"))
        for t in ("light", "dark"):
            s = d["themes"][t]["colors"]["surface"]
            self.assertEqual("#" + s["scrim"][3:], s["backdrop"], "scrim colour = backdrop colour")

    def test_13b_codex_report_values_not_present(self):
        old = json.loads((COLOR_DIR / LEGACY_REL).read_text(encoding="utf-8"))
        self.assertNotIn("pressed", old["themes"]["light"]["colors"]["accent"])  # 1.0 kept
        d = json.loads((COLOR_DIR / JSON_REL).read_text(encoding="utf-8"))
        light, dark = d["themes"]["light"]["colors"], d["themes"]["dark"]["colors"]
        self.assertEqual(light["accent"]["hover"], "#1F6FC1")
        self.assertEqual(light["accent"]["pressed"], "#185FA8")  # D-24
        self.assertEqual(dark["accent"]["hover"], "#55A9EF")
        for rel in (JSON_REL, PREVIOUS_REL, P12_REL, P11_REL, LEGACY_REL):
            text = (COLOR_DIR / rel).read_text(encoding="utf-8")
            for wrong in ("#2F86D8", "#1F68BD", "#49A8F0"):
                self.assertNotIn(wrong, text)

    # 14 — TBD manifest details and links ---------------------------------
    def test_14_all_13_open_tbd_ids_in_both_sources(self):
        d = json.loads((COLOR_DIR / JSON_REL).read_text(encoding="utf-8"))
        ids = [e["id"] for e in d["pending"]]
        text = (COLOR_DIR / "COLOR-SYSTEM.md").read_text(encoding="utf-8")
        md = re.split(r"^## 6\.", text, flags=re.M)[1]
        md_open, md_closed = re.split(r"^### 6\.1", md, flags=re.M)
        doc_ids = re.findall(r"^\| `(TBD-[A-Z]\d{2})` \|", md_open, re.M)
        closed = re.findall(r"^\| `(TBD-[A-Z]\d{2})` \|", md_closed.split("\n## ")[0], re.M)
        self.assertEqual(closed, ["TBD-C01", "TBD-C02", "TBD-C03", "TBD-C04"])
        self.assertEqual(len(ids), 13)
        self.assertEqual(ids, doc_ids)
        self.assertTrue(all(e["status"] == "TBD" for e in d["pending"]))

    def test_14b_partial_decision_mismatch(self):
        def edit(d):
            for e in d["pending"]:
                if e["id"] == "TBD-M01":
                    e["partialDecisions"] = []
                if e["id"] == "TBD-M03":
                    e["remainingOpen"] = "nic"
        self.fx.edit_json(edit)
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-M01: JSON partialDecisions [] != ['D-19', 'D-23']",
                        "TBD-M03: JSON remainingOpen differs")

    def test_14e_tbd_m01_stays_open_with_d23(self):
        d = json.loads((COLOR_DIR / JSON_REL).read_text(encoding="utf-8"))
        m01 = next(e for e in d["pending"] if e["id"] == "TBD-M01")
        self.assertEqual(m01["status"], "TBD")
        self.assertEqual(m01["partialDecisions"], ["D-19", "D-23"])
        self.assertIn("niezależnego źródła `environmentPreference`", m01["remainingOpen"])

    def test_14c_undefined_partial_decision(self):
        text = self.fx.read("COLOR-SYSTEM.md")
        text = text.replace("| §5 | D-20 |", "| §5 | D-99 |", 1)
        self.fx.write("COLOR-SYSTEM.md", text)
        self.fx.edit_json(lambda d: [e.update(partialDecisions=["D-99"]) for e in d["pending"]
                                     if e["id"] == "TBD-M02"])
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "partial decision D-99 is not defined")

    def test_14d_broken_link_and_anchor(self):
        self.fx.replace("COLOR-TOKENS.md", "[COLOR-SYSTEM.md §3.3](COLOR-SYSTEM.md#33-format-json",
                        "[COLOR-SYSTEM.md §3.3](COLOR-SYSTEM.md#33-zly-anchor")
        self.fx.replace("ADAPTIVE-GLASS.md", "(COLOR-SYSTEM.md)", "(COLOR-SYSTEMX.md)")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "anchor '#33-zly-anchor", "link target 'COLOR-SYSTEMX.md' not found")

    # 11 -----------------------------------------------------------------
    # 15 — kept 1.0–1.3 artefacts, D-25/D-26/D-27 changes, closed TBD --
    def test_15_legacy_file_missing(self):
        (self.fx.root / LEGACY_REL).unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "version 1.0 must stay available")

    def test_15a_previous_file_missing(self):
        (self.fx.root / PREVIOUS_REL).unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "version 1.3 must stay available")

    def test_15a3_version_12_file_missing(self):
        (self.fx.root / P12_REL).unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "version 1.2 must stay available")

    def test_15a2_version_11_file_missing(self):
        (self.fx.root / P11_REL).unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "version 1.1 must stay available")

    def test_15b_existing_value_changed_in_14(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["accent"].update(primary="#2676D3"))
        self.fx.replace("COLOR-TOKENS.md", "| `accent.primary` | `#2676D2` |",
                        "| `accent.primary` | `#2676D3` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light accent.primary: 1.3 value #2676D2 != 1.4 value #2676D3 "
                             "(existing values must not change)")

    def test_15b2_previous_version_must_stay_unchanged(self):
        path = self.fx.root / P11_REL
        d = json.loads(path.read_text(encoding="utf-8"))
        d["themes"]["dark"]["colors"]["accent"]["primary"] = "#3698E7"
        path.write_text(json.dumps(d, indent=2, ensure_ascii=False), encoding="utf-8")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "dark accent.primary: 1.0 value #3698E6 != 1.1 value #3698E7 "
                             "(version 1.1 must stay unchanged)")

    def test_15b2b_version_12_must_stay_unchanged(self):
        path = self.fx.root / P12_REL
        d = json.loads(path.read_text(encoding="utf-8"))
        d["themes"]["light"]["colors"]["border"]["strong"] = "#AABBCE"
        path.write_text(json.dumps(d, indent=2, ensure_ascii=False), encoding="utf-8")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light border.strong: 1.1 value #AABBCD != 1.2 value #AABBCE "
                             "(version 1.2 must stay unchanged)")

    def test_15b3_d25_value_must_match_decision(self):
        path = self.fx.root / P12_REL
        d = json.loads(path.read_text(encoding="utf-8"))
        d["themes"]["dark"]["colors"]["state"]["hover"] = "#365978"
        path.write_text(json.dumps(d, indent=2, ensure_ascii=False), encoding="utf-8")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "dark state.hover: 1.1 #29425F -> 1.2 #365978, decision D-25 approves")

    def test_15b4_d26_value_must_match_decision(self):
        path = self.fx.root / PREVIOUS_REL
        d = json.loads(path.read_text(encoding="utf-8"))
        d["themes"]["dark"]["colors"]["accent"]["pressed"] = "#2984EB"
        path.write_text(json.dumps(d, indent=2, ensure_ascii=False), encoding="utf-8")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "dark accent.pressed: 1.2 #2676D2 -> 1.3 #2984EB, decision D-26 approves")

    def test_15b5_d27_scrim_requires_alpha_and_unchanged_values(self):
        # surface.scrim is #AARRGGBB; an opaque value is a schema error.
        self.fx.edit_json(lambda d: d["themes"]["dark"]["colors"]["surface"].update(scrim="#050B14"))
        self.fx.replace("COLOR-TOKENS.md", "`#8F050B14`", "`#050B14`")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "surface.scrim require #AARRGGBB")

    def test_15b6_d27_changes_no_existing_value(self):
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["surface"].update(backdrop="#17283B"))
        self.fx.replace("COLOR-TOKENS.md", "| `surface.backdrop` | `#17283A` |", "| `surface.backdrop` | `#17283B` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "light surface.backdrop: 1.3 value #17283A != 1.4 value #17283B "
                             "(existing values must not change)")

    def test_15c_closed_item_still_pending(self):
        old = json.loads((self.fx.root / LEGACY_REL).read_text(encoding="utf-8"))
        c01 = [e for e in old["pending"] if e["id"] == "TBD-C01"][0]
        self.fx.edit_json(lambda d: d["pending"].append(c01))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-C01: closed in COLOR-SYSTEM.md §6.1 but still in JSON pending")

    def test_15d_item_removed_without_closing(self):
        self.fx.edit_json(lambda d: d.update(pending=[e for e in d["pending"]
                                                      if e["id"] != "TBD-C05"]))
        self.fx.replace("COLOR-SYSTEM.md", "| `TBD-C05` |", "| `TBD-X05` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-C05: removed from pending in 1.4 but not closed")

    def test_15e_closing_decision_must_exist(self):
        self.fx.replace("COLOR-SYSTEM.md", "| 2026-12-31, wersja 1.1 | D-24: Dark `#65B4F5` |",
                        "| 2026-12-31, wersja 1.1 | D-99: Dark `#65B4F5` |")
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "TBD-C01: closing decision")

    def test_15f_legacy_version_label(self):
        self.fx.edit_json(lambda d: d.update(version="1.3.0"))
        code, out = self.fx.run()
        self.assertEqual(code, 1, out)
        self.assertFail(out, "version '1.3.0' != '1.4.0'")

    def test_11_missing_json_file(self):
        (self.fx.root / JSON_REL).unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 2, out)
        self.assertFail(out, "file not found")
        self.assertNoTraceback(out)

    def test_11b_missing_markdown_file(self):
        (self.fx.root / "COLOR-TOKENS.md").unlink()
        code, out = self.fx.run()
        self.assertEqual(code, 2, out)
        self.assertFail(out, "COLOR-TOKENS.md: file not found")

    def test_11c_missing_root_directory(self):
        code, out = self.fx.run("--root", str(self.fx.root / "nope"))
        self.assertEqual(code, 2, out)
        self.assertFail(out, "directory not found")

    # 12 -----------------------------------------------------------------
    def test_12_exit_codes(self):
        self.assertEqual(self.fx.run()[0], 0)
        self.fx.edit_json(lambda d: d["themes"]["light"]["colors"]["text"].pop("primary"))
        self.assertEqual(self.fx.run()[0], 1, "validation FAIL must exit 1")
        (self.fx.root / JSON_REL).write_text("{", encoding="utf-8")
        self.assertEqual(self.fx.run()[0], 2, "input error must exit 2")
        p = subprocess.run([sys.executable, "-I", str(VALIDATOR), "--bogus"],
                           capture_output=True, text=True, timeout=60)
        self.assertEqual(p.returncode, 2)


if __name__ == "__main__":
    unittest.main()

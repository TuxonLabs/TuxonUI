#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Tuxon Color System 1.4 — validation helper (stdlib only, read-only).

Checks (each reported as PASS / WARNING / FAIL):
  input     the JSON and Markdown sources exist and the JSON parses
            (duplicate object keys are rejected)
  schema    document structure, required sections, data types, required
            colour groups, nested colour tree (D-14): keys are single
            lowercase words, a node is either an object or a HEX leaf, the
            reserved key 'value' holds a node's own colour; HEX format/length,
            #AARRGGBB notation for glass and surface.scrim, no unexpected values
  tokens    completeness against the token manifest in COLOR-TOKENS.md:
            missing / unexpected / duplicated tokens, tokens common to both
            themes present in both, one-theme tokens covered by a TBD entry
            (asymmetry is allowed — it is never forced to be symmetric)
  tbd       TBD manifest COLOR-SYSTEM.md §6 == JSON "pending": completeness,
            uniqueness, verbatim title / partial decisions / remaining scope,
            referenced documents; partial decisions exist in §2; closed items
            (§6.1) are unique, not pending and cite a decision from §2; every
            TBD id used anywhere is defined in §6 or §6.1
  paths     no '.' inside keys (hierarchy must be nested), no object/leaf
            collisions, unique semantic names, 'value' nodes listed in
            COLOR-SYSTEM.md §3.3
  docs      COLOR-TOKENS.md tables, ADAPTIVE-GLASS.md table, group list
            (COLOR-SYSTEM.md §3.2), API paths (§3.1), token counts
            (COLOR-TOKENS.md §9) and token/HEX/ratio cells of the contrast
            matrix (COLOR-ACCESSIBILITY.md §4.1–4.2) agree with the JSON
  links     relative links and #anchors between the colour documents resolve
  legacy    the previous versions tokens/tuxon-color-tokens-1.3.json, 1.2,
            1.1 and 1.0 are kept: they parse and pass the schema; along the
            chain 1.0 -> 1.1 -> 1.2 -> 1.3 -> 1.4 every token keeps its value
            in the next version except the values changed by that version's
            decision (VERSIONS: D-25 in 1.2, D-26 in 1.3, D-27 adds a token
            in 1.4; old and new value checked);
            TBD items removed from "pending" are closed (§6.1)

Token names: the semantic name of a colour is its JSON path without a
trailing '.value' (status.success.value -> status.success). Tables, the
contrast matrix and TBD entries use semantic names; API examples use paths.

Free-text prose is NOT interpreted: analytical, example and composited
colours in running text are never treated as tokens.

Usage:
  python3 validate_color_tokens.py [--root DIR] [--matrix]
    --root DIR  directory holding COLOR-*.md, ADAPTIVE-GLASS.md,
                tokens/tuxon-color-tokens-1.4.json and the kept 1.3, 1.2, 1.1 and 1.0 files
                (default: this tool's parent directory)
    --matrix    additionally print the contrast matrix (Markdown)

Exit codes: 0 = no FAIL (warnings allowed), 1 = at least one FAIL,
            2 = input error (missing file, unreadable or invalid JSON).

A calculated contrast ratio is a property of a colour pair, not proof that a
rendered component conforms to WCAG 2.2 AA. The tool never modifies files.
"""
import json
import re
import sys
from pathlib import Path

JSON_REL = Path("tokens") / "tuxon-color-tokens-1.4.json"
VERSION = "1.4.0"
PREVIOUS_REL = Path("tokens") / "tuxon-color-tokens-1.3.json"
PREVIOUS_VERSION = "1.3.0"
LEGACY_REL = Path("tokens") / "tuxon-color-tokens-1.0.json"
LEGACY_VERSION = "1.0.0"
# Version chain, oldest first; the last entry is the current version.
# Each entry: (file, version, decision, changes from the previous version).
# A change is (theme, token) -> (previous value, new value), approved by the
# Project Owner in that decision. Any other change of an existing value is a
# FAIL; new tokens may be added.
VERSIONS = [
    (LEGACY_REL, LEGACY_VERSION, None, {}),
    (Path("tokens") / "tuxon-color-tokens-1.1.json", "1.1.0", "D-24", {}),
    (Path("tokens") / "tuxon-color-tokens-1.2.json", "1.2.0", "D-25", {
        ("light", "state.hover"): ("#E8F1FA", "#C4DDF7"),
        ("light", "state.pressed"): ("#DCEAF8", "#ACCEF0"),
        ("dark", "state.hover"): ("#29425F", "#365979"),
        ("dark", "state.pressed"): ("#304B6A", "#42668A"),
    }),
    (PREVIOUS_REL, PREVIOUS_VERSION, "D-26", {
        ("dark", "accent.pressed"): ("#2676D2", "#2984EA"),
    }),
    # D-27 adds surface.scrim and changes no existing value.
    (JSON_REL, VERSION, "D-27", {}),
]
CHANGED_IN_CURRENT = VERSIONS[-1][3]
SYSTEM_MD = "COLOR-SYSTEM.md"
TOKENS_MD = "COLOR-TOKENS.md"
GLASS_MD = "ADAPTIVE-GLASS.md"
ACCESS_MD = "COLOR-ACCESSIBILITY.md"
MD_FILES = [SYSTEM_MD, TOKENS_MD, GLASS_MD, ACCESS_MD]

THEMES = ("light", "dark")
THEME_LABEL = {"light": "Modern Light", "dark": "Dark Elegant"}
# Groups defined in COLOR-SYSTEM.md §3.2 (also cross-checked against it).
REQUIRED_GROUPS = ("background", "surface", "text", "accent",
                   "state", "status", "border", "glass")
ALPHA_GROUPS = {"glass"}
# Tokens outside the alpha groups that are #AARRGGBB (D-27: the modal dimming
# layer is surface.backdrop with an opacity). Listed in COLOR-TOKENS.md.
ALPHA_TOKENS = {"surface.scrim"}

TOP_LEVEL = {"name": str, "version": str, "status": str, "description": str,
             "notation": dict, "themes": dict, "pendingNote": str,
             "pending": list}
THEME_KEYS = {"id": str, "displayName": str, "colors": dict}
PENDING_REQUIRED = {"id": str, "status": str, "decisionOwner": str,
                    "title": str, "document": str}
PENDING_REQUIRED.update({"partialDecisions": list, "remainingOpen": str})
PENDING_OPTIONAL = {"relatedTokens": list, "missingIn": list}
VALUE_KEY = "value"

HEX6 = re.compile(r"^#[0-9A-F]{6}$")
HEX8 = re.compile(r"^#[0-9A-F]{8}$")
HEX_ANY = re.compile(r"^#[0-9A-Fa-f]+$")
KEY_RE = re.compile(r"^[a-z]+$")
TOKEN_RE = re.compile(r"^[a-z]+(\.[a-z]+)+$")
TBD_RE = re.compile(r"TBD-[A-Z]\d{2}")
TBD_ID_RE = re.compile(r"^TBD-[A-Z]\d{2}$")
DEC_ID_RE = re.compile(r"^D-\d+$")


class InputError(Exception):
    pass


# --------------------------------------------------------------------------
# Reporting
# --------------------------------------------------------------------------
class Report:
    def __init__(self):
        self.items = []

    def add(self, level, area, msg):
        self.items.append((level, area, msg))

    def ok(self, area, msg):
        self.add("PASS", area, msg)

    def warn(self, area, msg):
        self.add("WARNING", area, msg)

    def fail(self, area, msg):
        self.add("FAIL", area, msg)

    def count(self, level):
        return sum(1 for i in self.items if i[0] == level)

    def area_failed(self, area):
        return any(l == "FAIL" and a == area for l, a, _ in self.items)

    def print(self):
        for level, area, msg in self.items:
            print(f"{level:<7} [{area}] {msg}")
        print(f"\nSUMMARY: PASS={self.count('PASS')} "
              f"WARNING={self.count('WARNING')} FAIL={self.count('FAIL')}")


# --------------------------------------------------------------------------
# Input
# --------------------------------------------------------------------------
def read_text(path):
    try:
        return path.read_text(encoding="utf-8")
    except FileNotFoundError:
        raise InputError(f"{path}: file not found")
    except (OSError, UnicodeDecodeError) as e:
        raise InputError(f"{path}: cannot read file ({e})")


def load_json(path):
    def no_dupes(pairs):
        seen = {}
        for k, v in pairs:
            if k in seen:
                raise InputError(f"{path}: duplicate JSON key '{k}'")
            seen[k] = v
        return seen

    text = read_text(path)
    try:
        return json.loads(text, object_pairs_hook=no_dupes)
    except json.JSONDecodeError as e:
        raise InputError(f"{path}: invalid JSON — {e.msg} "
                         f"(line {e.lineno}, column {e.colno})")


# --------------------------------------------------------------------------
# Schema
# --------------------------------------------------------------------------
def typename(t):
    return {str: "string", dict: "object", list: "array"}[t]


def check_schema(data, rep, jname):
    """Returns {theme: {token: value}} of well-formed tokens (or None if the
    structure is too broken to continue)."""
    area = "schema"
    if not isinstance(data, dict):
        rep.fail(area, f"{jname}: top level must be an object")
        return None
    for key, typ in TOP_LEVEL.items():
        if key not in data:
            rep.fail(area, f"{jname}: missing required section '{key}'")
        elif not isinstance(data[key], typ):
            rep.fail(area, f"{jname}: '{key}' must be {typename(typ)}")
    for key in data:
        if key not in TOP_LEVEL:
            rep.fail(area, f"{jname}: unexpected top-level section '{key}'")
    themes = data.get("themes")
    if not isinstance(themes, dict):
        return None
    for t in themes:
        if t not in THEMES:
            rep.fail(area, f"{jname}: unexpected theme '{t}'")
    flat, paths, values = {}, {}, {}
    for t in THEMES:
        flat[t], paths[t], values[t] = {}, {}, set()
        th = themes.get(t)
        if th is None:
            rep.fail(area, f"{jname}: missing theme '{t}'")
            continue
        if not isinstance(th, dict):
            rep.fail(area, f"{jname}: themes.{t} must be an object")
            continue
        for key, typ in THEME_KEYS.items():
            if key not in th:
                rep.fail(area, f"{jname}: themes.{t} missing '{key}'")
            elif not isinstance(th[key], typ):
                rep.fail(area, f"{jname}: themes.{t}.{key} must be {typename(typ)}")
        for key in th:
            if key not in THEME_KEYS:
                rep.fail(area, f"{jname}: themes.{t} has unexpected key '{key}'")
        colors = th.get("colors")
        if not isinstance(colors, dict):
            continue
        for g in REQUIRED_GROUPS:
            if g not in colors:
                rep.fail(area, f"{jname}: themes.{t}.colors missing required group '{g}'")
        for g, entries in colors.items():
            if g not in REQUIRED_GROUPS:
                rep.fail(area, f"{jname}: themes.{t}.colors has unexpected group '{g}'")
                continue
            if not isinstance(entries, dict):
                rep.fail(area, f"{jname}: themes.{t}.colors.{g} must be an object of tokens")
                continue
            walk(entries, g, g in ALPHA_GROUPS, t, jname, rep, flat[t], paths[t], values[t])
    pending = data.get("pending")
    if isinstance(pending, list):
        for n, e in enumerate(pending):
            where = f"{jname}: pending[{n}]"
            if not isinstance(e, dict):
                rep.fail(area, f"{where}: entry must be an object")
                continue
            where = f"{jname}: pending {e.get('id', f'[{n}]')}"
            for key, typ in PENDING_REQUIRED.items():
                if key not in e:
                    rep.fail(area, f"{where}: missing '{key}'")
                elif not isinstance(e[key], typ) or (typ is str and not e[key]):
                    rep.fail(area, f"{where}: '{key}' must be a non-empty {typename(typ)}")
                elif typ is list and not all(isinstance(x, str) and DEC_ID_RE.match(x)
                                             for x in e[key]):
                    rep.fail(area, f"{where}: '{key}' must list decision ids (D-<n>)")
            for key, typ in PENDING_OPTIONAL.items():
                if key in e and (not isinstance(e[key], typ)
                                 or not all(isinstance(x, str) for x in e[key])):
                    rep.fail(area, f"{where}: '{key}' must be an array of strings")
            for key in e:
                if key not in PENDING_REQUIRED and key not in PENDING_OPTIONAL:
                    rep.fail(area, f"{where}: unexpected key '{key}'")
            if isinstance(e.get("id"), str) and not TBD_ID_RE.match(e["id"]):
                rep.fail(area, f"{where}: id must match TBD-<letter><2 digits>")
            if e.get("status") not in (None, "TBD"):
                rep.fail(area, f"{where}: status '{e.get('status')}' — only 'TBD' is "
                               "allowed; resolving an item requires a Project Owner "
                               "decision and a documentation change")
            if isinstance(e.get("missingIn"), list):
                for t in e["missingIn"]:
                    if t not in THEMES:
                        rep.fail(area, f"{where}: missingIn has unknown theme '{t}'")
    if not rep.area_failed(area):
        rep.ok(area, f"{jname}: structure, types, groups, nested colour tree and "
                     "HEX notation valid")
    return Tokens(flat, paths, values)


class Tokens:
    """flat: {theme: {semantic name: HEX}}; paths: {theme: {JSON/QML path:
    HEX}}; values: {theme: {semantic names stored under '.value'}}"""

    def __init__(self, flat, paths, values):
        self.flat, self.paths, self.values = flat, paths, values


def check_hex(v, alpha, where, rep):
    exp = HEX8 if alpha else HEX6
    if exp.match(v):
        return True
    if not HEX_ANY.match(v):
        rep.fail("schema", f"{where}: '{v}' is not a HEX colour")
    elif v.upper() != v:
        rep.fail("schema", f"{where}: '{v}' must use uppercase HEX digits")
    elif alpha:
        rep.fail("schema", f"{where}: '{v}' has {len(v) - 1} digits; glass tokens and "
                           "surface.scrim require #AARRGGBB (8 digits, alpha first)")
    else:
        rep.fail("schema", f"{where}: '{v}' has {len(v) - 1} digits; opaque "
                           "tokens require #RRGGBB (6 digits)")
    return False


def walk(node, path, alpha, theme, jname, rep, flat, paths, values):
    """Recursively validate a nested colour object (D-14)."""
    where = f"{jname}: {theme} {path}"
    if not node:
        rep.fail("schema", f"{where}: empty object")
        return
    if VALUE_KEY in node and "." not in path:
        rep.fail("paths", f"{where}: '{VALUE_KEY}' directly under a group — a group "
                          "has no colour of its own")
    if VALUE_KEY in node and len(node) == 1:
        rep.warn("paths", f"{where}: object holds only '{VALUE_KEY}' — a role without "
                          "variants should be a plain leaf")
    for k, v in node.items():
        child = f"{path}.{k}"
        cwhere = f"{jname}: {theme} {child}"
        if "." in k:
            rep.fail("paths", f"{cwhere}: key '{k}' contains '.' — hierarchy must use "
                              "nested objects, not dotted keys (D-14)")
            continue
        if not KEY_RE.match(k):
            rep.fail("paths", f"{cwhere}: invalid key syntax '{k}' (expected one "
                              "lowercase word a–z)")
            continue
        if isinstance(v, dict):
            if k == VALUE_KEY:
                rep.fail("paths", f"{cwhere}: reserved key '{VALUE_KEY}' must be a colour "
                                  "leaf, not an object")
                continue
            walk(v, child, alpha, theme, jname, rep, flat, paths, values)
            continue
        if not isinstance(v, str):
            rep.fail("schema", f"{cwhere}: value must be a HEX string or an object, got "
                               f"{type(v).__name__} {json.dumps(v)}")
            continue
        semantic = path if k == VALUE_KEY else child
        if not check_hex(v, alpha or semantic in ALPHA_TOKENS, cwhere, rep):
            continue
        if semantic in flat:
            rep.fail("paths", f"{cwhere}: semantic name '{semantic}' is defined twice")
            continue
        flat[semantic] = v
        paths[child] = v
        if k == VALUE_KEY:
            values.add(semantic)


# --------------------------------------------------------------------------
# Markdown parsing (tables only — prose is never interpreted)
# --------------------------------------------------------------------------
TOKEN_ROW = re.compile(r"^\|\s*`([a-z][a-z.]*)`\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|")
GLASS_ROW = re.compile(r"^\|\s*`(glass\.[a-z.]+)`\s*\|\s*`?(#[0-9A-Fa-f]+)`?\s*\|\s*`?(#[0-9A-Fa-f]+)`?\s*\|")


def cell_value(cell):
    c = cell.strip().strip("`").strip()
    if c.startswith("#"):
        return ("hex", c)
    if c.startswith("—"):
        return ("missing", TBD_RE.findall(cell))
    return ("other", c)


def parse_tokens_md(text):
    """Token manifest: [(line, token, light_cell, dark_cell)] from rows whose
    second/third cell is a HEX or a '—' placeholder."""
    rows = []
    for n, line in enumerate(text.splitlines(), 1):
        m = TOKEN_ROW.match(line)
        if not m or m.group(1).startswith("glass."):
            continue
        lc, dc = cell_value(m.group(2)), cell_value(m.group(3))
        if lc[0] == "other" or dc[0] == "other":
            continue  # not a token table row
        rows.append((n, m.group(1), lc, dc))
    return rows


def parse_glass_md(text):
    return [(n, m.group(1), m.group(2), m.group(3))
            for n, line in enumerate(text.splitlines(), 1)
            for m in [GLASS_ROW.match(line)] if m]


def section(text, start_pat, end_pat):
    m = re.search(start_pat, text, re.M)
    if not m:
        return None
    rest = text[m.end():]
    e = re.search(end_pat, rest, re.M)
    return rest[:e.start()] if e else rest


def parse_tbd_manifest(text):
    sec = section(text, r"^## 6\.", r"^## ")
    if sec is None:
        return None
    sec = re.split(r"^### 6\.1", sec, maxsplit=1, flags=re.M)[0]
    return re.findall(r"^\|\s*`(TBD-[A-Z]\d{2})`\s*\|\s*(.+?)\s*\|\s*(.+?)\s*\|"
                      r"\s*(.+?)\s*\|\s*(.+?)\s*\|\s*$", sec, re.M)


def parse_tbd_closed(text):
    """Closed TBD items, COLOR-SYSTEM.md §6.1: [(id, title, closed, decision)]."""
    sec = section(text, r"^### 6\.1", r"^##") or ""
    return re.findall(r"^\|\s*`(TBD-[A-Z]\d{2})`\s*\|\s*(.+?)\s*\|\s*(.+?)\s*\|"
                      r"\s*(.+?)\s*\|\s*$", sec, re.M)


def parse_decisions(text):
    sec = section(text, r"^## 2\.", r"^## ") or ""
    return re.findall(r"^\|\s*(D-\d+)\s*\|", sec, re.M)


def decision_list(cell):
    c = cell.strip()
    return [] if c in ("—", "-", "") else [x.strip() for x in c.split(",")]


def doc_ref(cell):
    m = re.match(r"\[[^\]]+\]\(([^)#]+)", cell)
    return m.group(1) if m else f"{SYSTEM_MD} {cell}"


# --------------------------------------------------------------------------
# Checks
# --------------------------------------------------------------------------
def check_tokens(flat, docs, pending, rep):
    area = "tokens"
    text = docs[TOKENS_MD]
    rows = parse_tokens_md(text)
    if not rows:
        rep.fail(area, f"{TOKENS_MD}: no token table rows found")
        return {}
    manifest, seen = {}, {}
    for n, token, lc, dc in rows:
        if token in seen:
            rep.fail(area, f"{TOKENS_MD}:{n}: token '{token}' duplicated "
                           f"(first at line {seen[token]})")
            continue
        seen[token] = n
        manifest[token] = {"light": lc, "dark": dc, "line": n}
    covered = {}
    for e in pending or []:
        if isinstance(e, dict):
            for tok in e.get("relatedTokens", []) or []:
                covered.setdefault(tok, []).append(e)
    asym = []
    for token, m in manifest.items():
        kinds = {t: m[t][0] for t in THEMES}
        for t in THEMES:
            kind, val = m[t]
            if kind == "missing":
                if not val:
                    rep.fail(area, f"{TOKENS_MD}:{m['line']}: {token} has no value in "
                                   f"{THEME_LABEL[t]} but the cell cites no TBD id")
                if token in flat[t]:
                    rep.fail(area, f"{t} {token}: present in JSON ({flat[t][token]}) but "
                                   f"{TOKENS_MD} marks it as having no approved value")
            elif token not in flat[t]:
                rep.fail(area, f"{t} {token}: missing in JSON (documented in "
                               f"{TOKENS_MD}:{m['line']} as {val})")
        if kinds["light"] == "hex" and kinds["dark"] == "hex":
            continue  # common token: presence in both checked above
        if kinds["light"] == "missing" and kinds["dark"] == "missing":
            rep.fail(area, f"{TOKENS_MD}:{m['line']}: {token} has no value in either theme")
            continue
        missing_in = [t for t in THEMES if kinds[t] == "missing"]
        asym.append(f"{token} (missing in {', '.join(missing_in)})")
        entries = covered.get(token, [])
        cited = set(m[missing_in[0]][1])
        good = [e for e in entries if e.get("missingIn") == missing_in
                and e.get("id") in cited]
        if not good:
            rep.fail(area, f"{token}: present only in "
                           f"{', '.join(t for t in THEMES if t not in missing_in)}; "
                           f"no JSON pending entry with relatedTokens=[{token}], "
                           f"missingIn={missing_in} and an id cited in {TOKENS_MD} "
                           f"({', '.join(sorted(cited)) or 'none'})")
    for t in THEMES:
        for token in flat[t]:
            if token.startswith("glass."):
                continue
            if token not in manifest:
                rep.fail(area, f"{t} {token}: unexpected token — not in {TOKENS_MD}")
    if not rep.area_failed(area):
        rep.ok(area, f"{TOKENS_MD}: {len(manifest)} tokens; JSON complete for both themes")
        if asym:
            rep.ok(area, "one-theme tokens covered by TBD entries (asymmetry allowed): "
                         + "; ".join(asym))
    return manifest


def check_tbd(data, docs, rep):
    area = "tbd"
    rows = parse_tbd_manifest(docs[SYSTEM_MD])
    if rows is None:
        rep.fail(area, f"{SYSTEM_MD}: section '## 6.' (TBD manifest) not found")
        return
    doc_ids = [r[0] for r in rows]
    pend = [e for e in data.get("pending", []) if isinstance(e, dict)] \
        if isinstance(data.get("pending"), list) else []
    json_ids = [e.get("id") for e in pend]
    for label, ids in ((f"{SYSTEM_MD} §6", doc_ids), ("JSON pending", json_ids)):
        dup = sorted({i for i in ids if ids.count(i) > 1})
        for i in dup:
            rep.fail(area, f"{label}: {i} listed {ids.count(i)} times")
    for i in sorted(set(doc_ids) - set(json_ids)):
        rep.fail(area, f"{i}: in {SYSTEM_MD} §6 but missing in JSON pending")
    for i in sorted(set(json_ids) - set(doc_ids), key=str):
        rep.fail(area, f"{i}: in JSON pending but not in {SYSTEM_MD} §6")
    by_id = {e.get("id"): e for e in pend}
    decisions = set(parse_decisions(docs[SYSTEM_MD]))
    for i, title, ref, dec, remaining in rows:
        for d in decision_list(dec):
            if d not in decisions:
                rep.fail(area, f"{SYSTEM_MD} §6 {i}: partial decision {d} is not defined "
                               f"in {SYSTEM_MD} §2")
        e = by_id.get(i)
        if not e:
            continue
        if e.get("partialDecisions") != decision_list(dec):
            rep.fail(area, f"{i}: JSON partialDecisions {e.get('partialDecisions')} != "
                           f"{decision_list(dec)} from {SYSTEM_MD} §6")
        if e.get("remainingOpen") != remaining:
            rep.fail(area, f"{i}: JSON remainingOpen differs from {SYSTEM_MD} §6 "
                           f"(docs: {remaining!r}; json: {e.get('remainingOpen')!r})")
        if e.get("title") != title:
            rep.fail(area, f"{i}: JSON title differs from {SYSTEM_MD} §6 "
                           f"(docs: {title!r}; json: {e.get('title')!r})")
        if e.get("document") != doc_ref(ref):
            rep.fail(area, f"{i}: JSON document {e.get('document')!r} != "
                           f"{doc_ref(ref)!r} from {SYSTEM_MD} §6")
    # closed items (§6.1): unique, not open, not pending, decided in §2
    closed = parse_tbd_closed(docs[SYSTEM_MD])
    closed_ids = [c[0] for c in closed]
    for i in sorted({i for i in closed_ids if closed_ids.count(i) > 1}):
        rep.fail(area, f"{SYSTEM_MD} §6.1: {i} listed {closed_ids.count(i)} times")
    for i, _title, _when, dec in closed:
        if i in doc_ids:
            rep.fail(area, f"{i}: listed both as open (§6) and closed (§6.1)")
        if i in json_ids:
            rep.fail(area, f"{i}: closed in {SYSTEM_MD} §6.1 but still in JSON pending")
        cited = re.findall(r"D-\d+", dec)
        if not cited or any(d not in decisions for d in cited):
            rep.fail(area, f"{SYSTEM_MD} §6.1 {i}: closing decision {cited or dec!r} "
                           f"is not defined in {SYSTEM_MD} §2")
    # every TBD id referenced anywhere must be defined in the manifest
    defined = set(doc_ids) | set(closed_ids)
    for name, text in docs.items():
        for n, line in enumerate(text.splitlines(), 1):
            for i in TBD_RE.findall(line):
                if i not in defined:
                    rep.fail(area, f"{name}:{n}: {i} is referenced but not defined "
                                   f"in {SYSTEM_MD} §6")
    if not rep.area_failed(area):
        rep.ok(area, f"{len(doc_ids)} TBD ids — {SYSTEM_MD} §6 == JSON pending "
                     "(complete, unique, title / partial decisions / remaining scope verbatim, "
                     f"all references defined); {len(closed_ids)} closed in §6.1")


def check_paths(tok, docs, rep):
    area = "paths"
    flat = tok.flat
    names = sorted(set(flat["light"]) | set(flat["dark"]))
    bad = [n for n in names if not TOKEN_RE.match(n)]
    for n in bad:
        rep.fail(area, f"semantic token name '{n}': invalid syntax")
    # the same semantic name must use the same JSON shape in both themes
    for n in names:
        if all(n in flat[t] for t in THEMES):
            shapes = {t: n in tok.values[t] for t in THEMES}
            if shapes["light"] != shapes["dark"]:
                rep.fail(area, f"{n}: stored as '{n}.{VALUE_KEY}' in one theme and as a "
                               "plain leaf in the other")
    # '.value' nodes must be exactly those listed in COLOR-SYSTEM.md §3.3
    sec = section(docs[SYSTEM_MD], r"^### 3\.3", r"^## ") or ""
    listed = dict(re.findall(r"^\|\s*`([a-z.]+)`\s*\|\s*`([a-z.]+\.value)`\s*\|", sec, re.M))
    actual = set().union(*(tok.values[t] for t in THEMES))
    for n in sorted(actual - set(listed)):
        rep.fail(area, f"{n}: stored under '.{VALUE_KEY}' in JSON but not listed in "
                       f"{SYSTEM_MD} §3.3")
    for n in sorted(set(listed) - actual):
        rep.fail(area, f"{n}: listed in {SYSTEM_MD} §3.3 but JSON has no '{n}.{VALUE_KEY}'")
    for n, pth in listed.items():
        if pth != f"{n}.{VALUE_KEY}":
            rep.fail(area, f"{SYSTEM_MD} §3.3: '{n}' maps to '{pth}', expected '{n}.{VALUE_KEY}'")
    if not rep.area_failed(area):
        rep.ok(area, f"{len(names)} semantic names unique; no dotted keys; no object/leaf "
                     f"collisions; {len(actual)} '.{VALUE_KEY}' nodes == {SYSTEM_MD} §3.3")


def check_docs(tok, docs, manifest, rep):
    area = "docs"
    flat = tok.flat
    # 1. COLOR-TOKENS.md values
    mism = 0
    for token, m in manifest.items():
        for t in THEMES:
            kind, val = m[t]
            if kind == "hex" and token in flat[t] and flat[t][token] != val:
                mism += 1
                rep.fail(area, f"{TOKENS_MD}:{m['line']}: {t} {token} docs={val} "
                               f"json={flat[t][token]}")
            elif kind == "hex" and not (HEX8.match(val) if token in ALPHA_TOKENS else HEX6.match(val)):
                mism += 1
                rep.fail(area, f"{TOKENS_MD}:{m['line']}: {t} {token} '{val}' is not "
                               f"{'#AARRGGBB' if token in ALPHA_TOKENS else '#RRGGBB'}")
    if not mism:
        rep.ok(area, f"{TOKENS_MD}: all token table values == JSON")
    # 2. ADAPTIVE-GLASS.md
    rows = parse_glass_md(docs[GLASS_MD])
    if not rows:
        rep.fail(area, f"{GLASS_MD}: glass value table not found")
    else:
        errs = 0
        doc_glass = set()
        for n, token, lv, dv in rows:
            doc_glass.add(token)
            for t, v in (("light", lv), ("dark", dv)):
                if not HEX8.match(v):
                    errs += 1
                    rep.fail(area, f"{GLASS_MD}:{n}: {t} {token} '{v}' is not #AARRGGBB")
                elif flat[t].get(token) != v:
                    errs += 1
                    rep.fail(area, f"{GLASS_MD}:{n}: {t} {token} docs={v} "
                                   f"json={flat[t].get(token)}")
        for t in THEMES:
            for token in flat[t]:
                if token.startswith("glass.") and token not in doc_glass:
                    errs += 1
                    rep.fail(area, f"{t} {token}: in JSON but not in {GLASS_MD} table")
        if not errs:
            rep.ok(area, f"{GLASS_MD}: glass table == JSON ({len(rows)} tokens)")
    # 3. Group list §3.2
    sec = section(docs[SYSTEM_MD], r"^### 3\.2", r"^##")
    groups = re.findall(r"^\|\s*`([a-z]+)`\s*\|", sec or "", re.M)
    if set(groups) != set(REQUIRED_GROUPS) or len(groups) != len(set(groups)):
        rep.fail(area, f"{SYSTEM_MD} §3.2 groups {groups} != required {list(REQUIRED_GROUPS)}")
    else:
        rep.ok(area, f"{SYSTEM_MD} §3.2: {len(groups)} groups == validator schema")
    # 4. API examples §3.1 (existence only; no mapping is decided here)
    sec = section(docs[SYSTEM_MD], r"^### 3\.1", r"^##")
    api = re.findall(r"^TuxonTheme\.colors\.([a-z.]+)\s*$", sec or "", re.M)
    if not api:
        rep.fail(area, f"{SYSTEM_MD} §3.1: no TuxonTheme.colors.* examples found")
    else:
        miss = [(p, t) for p in api for t in THEMES if p not in tok.paths[t]]
        for p, t in miss:
            rep.fail(area, f"{SYSTEM_MD} §3.1: TuxonTheme.colors.{p} is not a colour leaf "
                           f"in {t} (the document states all paths exist in both themes)")
        if not miss:
            rep.ok(area, f"{SYSTEM_MD} §3.1: {len(api)} API paths are colour leaves "
                         "in both themes")
    # 5. Counts table §9
    sec = section(docs[TOKENS_MD], r"^## 9\.", r"^## ") or ""
    counted = 0
    for t in THEMES:
        m = re.search(rf"^\|\s*{THEME_LABEL[t]}\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|\s*(\d+)\s*\|",
                      sec, re.M)
        if not m:
            rep.fail(area, f"{TOKENS_MD} §9: count row for {THEME_LABEL[t]} not found")
            continue
        opaque = sum(1 for k in flat[t] if not k.startswith("glass.") and k not in ALPHA_TOKENS)
        glass = len(flat[t]) - opaque
        got = tuple(int(x) for x in m.groups())
        if got != (opaque, glass, opaque + glass):
            rep.fail(area, f"{TOKENS_MD} §9: {THEME_LABEL[t]} counts {got} != JSON "
                           f"{(opaque, glass, opaque + glass)}")
        else:
            counted += 1
    if counted == 2:
        rep.ok(area, f"{TOKENS_MD} §9: token counts == JSON")
    # 6. Contrast matrix §4.1–4.2: token/HEX cells, ratio and verdict
    check_matrix(flat, docs[ACCESS_MD], rep)


LINK_RE = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)\)")


def slugify(heading):
    """GitHub-style heading anchor."""
    h = heading.strip().lower()
    h = re.sub(r"[^\w\- ]", "", h)
    return h.replace(" ", "-")


def anchors(text):
    out, seen = set(), {}
    in_code = False
    for line in text.splitlines():
        if line.startswith("```"):
            in_code = not in_code
            continue
        m = None if in_code else re.match(r"^#{1,6}\s+(.*?)\s*$", line)
        if m:
            base = slugify(m.group(1))
            n = seen.get(base, 0)
            out.add(base if n == 0 else f"{base}-{n}")
            seen[base] = n + 1
    return out


def check_links(root, docs, rep):
    area = "links"
    checked, outside, errs = 0, 0, 0
    for name, text in docs.items():
        in_code = False
        for n, line in enumerate(text.splitlines(), 1):
            if line.startswith("```"):
                in_code = not in_code
                continue
            if in_code:
                continue
            for target in LINK_RE.findall(re.sub(r"`[^`]*`", "", line)):
                if re.match(r"^[a-z]+:", target):
                    continue  # external URL — not checked
                file_part, _, frag = target.partition("#")
                dest = (root / name).parent / file_part if file_part else root / name
                try:
                    dest.resolve().relative_to(root.resolve())
                except ValueError:
                    outside += 1
                    continue
                checked += 1
                if not dest.exists():
                    errs += 1
                    rep.fail(area, f"{name}:{n}: link target '{file_part}' not found")
                    continue
                if frag and dest.suffix == ".md":
                    if frag not in anchors(dest.read_text(encoding="utf-8")):
                        errs += 1
                        rep.fail(area, f"{name}:{n}: anchor '#{frag}' not found in "
                                       f"{dest.name}")
    if not errs:
        msg = f"{checked} relative links and anchors resolve"
        if outside:
            msg += f" ({outside} links outside the colour directory not checked)"
        rep.ok(area, msg)


MATRIX_ROW = re.compile(
    r"^\|\s*([A-L]) [^|]*\|\s*`([a-z.]+)`\s+(#[0-9A-Fa-f]+)\s*\|\s*`([a-z.]+)`\s+"
    r"(#[0-9A-Fa-f]+)\s*\|\s*([\d.]+):1\s*\|\s*([^|]+?)\s*\|\s*(PASS|FAIL|info)\s*\|")


def check_matrix(flat, text, rep):
    area = "docs"
    rows, theme, errs = 0, None, 0
    for n, line in enumerate(text.splitlines(), 1):
        if line.startswith("### 4.1"):
            theme = "light"
        elif line.startswith("### 4.2"):
            theme = "dark"
        elif line.startswith("#"):
            theme = None
        m = MATRIX_ROW.match(line) if theme else None
        if not m:
            continue
        rows += 1
        _, fg, fgh, bg, bgh, printed, th, verdict = m.groups()
        where = f"{ACCESS_MD}:{n}: {theme}"
        ok = True
        for tok, h in ((fg, fgh), (bg, bgh)):
            if flat[theme].get(tok) != h:
                ok = False
                rep.fail(area, f"{where} {tok} docs={h} json={flat[theme].get(tok)}")
        if not ok:
            errs += 1
            continue
        r = ratio(fgh, bgh)
        exp_verdict = "info" if th.strip() == "—" else (
            "PASS" if r >= float(th.split(":")[0]) else "FAIL")
        if f"{r:.2f}" != printed or verdict != exp_verdict:
            errs += 1
            rep.fail(area, f"{where} {fg}/{bg}: docs {printed}:1 {verdict}, "
                           f"calculated {r:.2f}:1 {exp_verdict}")
    if rows == 0:
        rep.fail(area, f"{ACCESS_MD}: no contrast matrix rows found in §4.1–4.2")
    elif not errs:
        rep.ok(area, f"{ACCESS_MD} §4.1–4.2: {rows} matrix rows — token HEX, ratio and "
                     "verdict == recalculation")


# --------------------------------------------------------------------------
# Colour math (WCAG 2.x relative luminance, sRGB)
# --------------------------------------------------------------------------
def rgb(hex6):
    h = hex6.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def argb(hex8):
    h = hex8.lstrip("#")
    return int(h[0:2], 16) / 255.0, tuple(int(h[i:i + 2], 16) for i in (2, 4, 6))


def over(hex8, backdrop):
    """Source-over composite of #AARRGGBB on an opaque backdrop (8-bit sRGB,
    straight alpha, blending in gamma-encoded space as Qt Quick does by
    default). Returns #RRGGBB."""
    a, src = argb(hex8)
    dst = rgb(backdrop)
    return "#" + "".join(f"{round(a * s + (1 - a) * d):02X}" for s, d in zip(src, dst))


def lum(hex6):
    def ch(c):
        c /= 255.0
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (ch(c) for c in rgb(hex6))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def ratio(a, b):
    la, lb = lum(a), lum(b)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


# --------------------------------------------------------------------------
# Contrast matrix definition: (fg, bg, threshold, category)
#   threshold None = informational (WCAG sets no minimum, e.g. disabled).
# --------------------------------------------------------------------------
SURFACES = ["background.primary", "background.secondary", "surface.base",
            "surface.raised", "surface.inset", "surface.overlay"]


def pairs(t):
    p = []
    for fg in ["text.primary", "text.secondary", "text.tertiary"]:
        for bg in SURFACES:
            p.append((fg, bg, 4.5, "A text/surface"))
    for bg in ["state.hover", "state.pressed", "state.selected", "accent.subtle"]:
        p.append(("text.primary", bg, 4.5, "B text/state"))
        p.append(("text.secondary", bg, 4.5, "B text/state"))
    p.append(("state.selection.foreground", "state.selection.background", 4.5, "B text/state"))
    for bg in ["accent.strong", "accent.primary", "accent.hover", "accent.pressed", "accent.bright"]:
        p.append(("accent.foreground", bg, 4.5, "C accent"))
    for bg in ["background.primary", "surface.base", "surface.raised", "accent.subtle", "state.selected"]:
        p.append(("accent.text", bg, 4.5, "C accent"))
    for s in ["success", "warning", "error", "info"]:
        p.append((f"status.{s}", f"status.{s}.surface", 4.5, "D status"))
        p.append(("text.primary", f"status.{s}.surface", 4.5, "D status"))
        p.append((f"status.{s}", "surface.base", 4.5, "D status"))
        p.append((f"status.{s}", "background.primary", 4.5, "D status"))
    for b in ["border.subtle", "border.default", "border.strong"]:
        for bg in ["background.primary", "surface.base", "surface.raised"]:
            p.append((b, bg, 3.0, "E border"))
    for f in ["state.focus", "border.focus"]:
        for bg in ["background.primary", "surface.base", "surface.raised", "accent.subtle", "state.selected"]:
            p.append((f, bg, 3.0, "F focus"))
    for bg in ["background.primary", "surface.base"]:
        p.append(("accent.primary", bg, 3.0, "G component"))
    for s in ["state.hover", "state.pressed", "state.selected"]:
        p.append((s, "surface.base", 3.0, "H state indication"))
    for bg in ["state.selected", "state.hover", "state.pressed",
               "background.secondary", "surface.base"]:
        p.append(("state.indicator", bg, 3.0, "K indicator"))
    for bg in SURFACES:
        p.append(("border.control", bg, 3.0, "L control boundary"))
    p.append(("text.disabled", "surface.base", None, "I disabled"))
    p.append(("text.disabled", "state.disabled", None, "I disabled"))
    # No 'inverse surface' token exists (usage TBD); the inverted pair is
    # reported for information only.
    p.append(("text.inverse", "text.primary", None, "J inverse"))
    return [x for x in p if x[0] in t and x[1] in t]


def glass_rows(t):
    """Composite glass.surface on reference backdrops; worst case is bounded
    by pure black and pure white backdrops because compositing is linear per
    channel and luminance is monotonic in each channel."""
    rows = []
    gs = t["glass.surface"]
    for label, back in [("background.primary", t["background.primary"]),
                        ("surface.base", t["surface.base"]),
                        ("#000000 (bound)", "#000000"),
                        ("#FFFFFF (bound)", "#FFFFFF")]:
        comp = over(gs, back)
        rows.append((label, comp,
                     ratio(t["text.primary"], comp),
                     ratio(t["text.secondary"], comp),
                     ratio(t["text.tertiary"], comp)))
    return rows


def matrix(themes):
    for name, t in themes.items():
        print(f"\n### {name}\n")
        print("| Kat. | Pierwszy plan | Tło | Ratio | Próg | Wynik obliczeń |")
        print("|---|---|---|---:|---:|---|")
        for fg, bg, th, cat in pairs(t):
            r = ratio(t[fg], t[bg])
            res = "info" if th is None else ("PASS" if r >= th else "FAIL")
            ths = "—" if th is None else f"{th}:1"
            print(f"| {cat} | `{fg}` {t[fg]} | `{bg}` {t[bg]} | {r:.2f}:1 | {ths} | {res} |")
        if "glass.surface" not in t:
            continue
        print(f"\nglass.surface {t['glass.surface']} composited (source-over, gamma space):\n")
        print("| Podłoże | Kolor wynikowy | text.primary | text.secondary | text.tertiary |")
        print("|---|---|---:|---:|---:|")
        for label, comp, a, b, c in glass_rows(t):
            print(f"| {label} | {comp} | {a:.2f}:1 | {b:.2f}:1 | {c:.2f}:1 |")
        gb = t["glass.border"]
        for back in ["background.primary", "surface.base"]:
            comp_surface = over(t["glass.surface"], t[back])
            comp_border = over(gb, t[back])
            print(f"\nglass.border {gb} on {back}: composite {comp_border}, "
                  f"vs glass.surface composite {comp_surface}: {ratio(comp_border, comp_surface):.2f}:1, "
                  f"vs {back}: {ratio(comp_border, t[back]):.2f}:1")


# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------
def parse_args(argv):
    root = Path(__file__).resolve().parent.parent
    show_matrix = False
    args = list(argv)
    while args:
        a = args.pop(0)
        if a == "--matrix":
            show_matrix = True
        elif a == "--root":
            if not args:
                raise InputError("--root requires a directory argument")
            root = Path(args.pop(0))
        elif a in ("-h", "--help"):
            print(__doc__)
            sys.exit(0)
        else:
            raise InputError(f"unknown argument '{a}' (see --help)")
    return root, show_matrix


def load_kept(root, rel, version, rep, area):
    """A kept earlier version: present, parses, passes the schema, right version."""
    path = root / rel
    label = version.rsplit(".", 1)[0]
    if not path.is_file():
        rep.fail(area, f"{rel}: missing (version {label} must stay available)")
        return None, None
    try:
        old = load_json(path)
    except InputError as e:
        rep.fail(area, str(e))
        return None, None
    sub = Report()
    otok = check_schema(old, sub, str(rel))
    if otok is None or sub.count("FAIL"):
        rep.fail(area, f"{rel}: schema check failed")
        return None, None
    if old.get("version") != version:
        rep.fail(area, f"{rel}: version {old.get('version')!r} != {version!r}")
    return old, otok


def check_legacy(root, data, flat, docs, rep):
    """Earlier versions stay available; existing values change only by decision."""
    area = "legacy"
    if data.get("version") != VERSION:
        rep.fail(area, f"{JSON_REL}: version {data.get('version')!r} != {VERSION!r}")
    kept = [load_kept(root, rel, ver, rep, area) for rel, ver, _, _ in VERSIONS[:-1]]
    flats = [tok.flat if tok is not None else None for _, tok in kept] + [flat]
    label = [ver.rsplit(".", 1)[0] for _, ver, _, _ in VERSIONS]
    changed, added = [], []
    for i in range(1, len(VERSIONS)):
        older, newer = flats[i - 1], flats[i]
        if older is None or newer is None:
            continue
        a, b = label[i - 1], label[i]
        dec, changes = VERSIONS[i][2], VERSIONS[i][3]
        current = i == len(VERSIONS) - 1
        for t in THEMES:
            for token, value in older[t].items():
                now = newer[t].get(token)
                allowed = changes.get((t, token))
                if allowed is not None:
                    if (value, now) != allowed:
                        rep.fail(area, f"{t} {token}: {a} {value} -> {b} {now}, decision {dec} "
                                       f"approves {allowed[0]} -> {allowed[1]}")
                    elif current:
                        changed.append(f"{t} {token} {value}->{now}")
                elif now != value:
                    why = "existing values must not change" if current else \
                        f"version {b} must stay unchanged"
                    rep.fail(area, f"{t} {token}: {a} value {value} != {b} value {now} ({why})")
            if current:
                added += [f"{t} {k} {v}" for k, v in newer[t].items() if k not in older[t]]
    prev = kept[-1][0]
    if prev is None:
        return
    a, b = label[-2], label[-1]
    old_ids = {e.get("id") for e in prev.get("pending", []) if isinstance(e, dict)}
    new_ids = {e.get("id") for e in data.get("pending", []) if isinstance(e, dict)}
    closed_ids = {c[0] for c in parse_tbd_closed(docs[SYSTEM_MD])}
    for i in sorted(new_ids - old_ids):
        rep.fail(area, f"{i}: pending in {b} but not in {a} (new items need a decision record)")
    for i in sorted((old_ids - new_ids) - closed_ids):
        rep.fail(area, f"{i}: removed from pending in {b} but not closed in {SYSTEM_MD} §6.1")
    if not rep.area_failed(area):
        rep.ok(area, f"versions {', '.join(label[:-1])} kept (schema PASS); each keeps every value "
                     f"of the one before except approved changes; changed in {b} "
                     f"({VERSIONS[-1][2]}): {'; '.join(changed) or 'none'}; "
                     f"added in {b}: {'; '.join(added) or 'none'}")


def run(root, show_matrix=False):
    rep = Report()
    if not root.is_dir():
        raise InputError(f"{root}: directory not found")
    data = load_json(root / JSON_REL)
    docs = {name: read_text(root / name) for name in MD_FILES}
    rep.ok("input", f"{JSON_REL} parsed (no duplicate keys); "
                    f"{len(MD_FILES)} Markdown sources read")
    tok = check_schema(data, rep, str(JSON_REL))
    if tok is None:
        return rep, None
    pending = data.get("pending") if isinstance(data.get("pending"), list) else []
    manifest = check_tokens(tok.flat, docs, pending, rep)
    check_tbd(data, docs, rep)
    check_paths(tok, docs, rep)
    check_docs(tok, docs, manifest, rep)
    check_links(root, docs, rep)
    check_legacy(root, data, tok.flat, docs, rep)
    return rep, tok.flat


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    try:
        root, show_matrix = parse_args(argv)
        rep, flat = run(root, show_matrix)
    except InputError as e:
        print(f"FAIL    [input] {e}")
        print("\nSUMMARY: input error — validation not performed")
        return 2
    counts = {t: len(flat[t]) for t in THEMES} if flat else {}
    if counts:
        print(f"JSON tokens: light={counts['light']} dark={counts['dark']}")
    rep.print()
    if show_matrix and flat and not rep.count("FAIL"):
        matrix(flat)
    elif show_matrix:
        print("\n(matrix not printed: fix FAIL items first)")
    return 1 if rep.count("FAIL") else 0


if __name__ == "__main__":
    sys.exit(main())

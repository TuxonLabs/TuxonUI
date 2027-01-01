#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Tuxon Foundation Tokens 1.0 — validation helper (stdlib only, read-only).

Checks (FOUNDATION-TOKENS.md §5):
  input       the JSON parses; duplicate object keys are rejected
  structure   top-level fields, no keys outside the schema, key format,
              the complete set of paths of §4
  values      positive integers; weights 100..900 in steps of 100;
              type.family is a non-empty string
  consistency space, size, radius and type ordering; typeWeight and
              typeLineHeight have exactly the roles of type;
              typeLineHeight.<role> >= type.<role>
  docs        the value table of FOUNDATION-TOKENS.md §4 equals the JSON

Structure, value and consistency rules are implemented once, in
tools/tokens/tuxon_tokens/model.py (stage 1 of the token generator), so the
library can never be generated from a file this tool rejects.

Usage: python3 validate_foundation_tokens.py [--json FILE] [--doc FILE]
Exit codes: 0 = PASS, 1 = at least one FAIL, 2 = input error.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "tools" / "tokens"))

from tuxon_tokens.model import TokenError, read_foundation  # noqa: E402

DEFAULT_JSON = HERE.parent / "tuxon-foundation-tokens-1.0.json"
DEFAULT_DOC = HERE.parent / "FOUNDATION-TOKENS.md"


def _no_duplicates(pairs):
    seen = {}
    for k, v in pairs:
        if k in seen:
            raise ValueError(f"duplicate key '{k}'")
        seen[k] = v
    return seen


def check_input(path):
    try:
        json.loads(Path(path).read_text(encoding="utf-8"), object_pairs_hook=_no_duplicates)
    except (OSError, ValueError) as e:
        return str(e)
    return None


def parse_value_table(text):
    """Rows of the §4 table: `group.first`, `second`, ... | v1, v2, ... | status."""
    m = re.search(r"^## 4\. .*?$(.*?)^## 5\.", text, re.S | re.M)
    if not m:
        raise ValueError("FOUNDATION-TOKENS.md: section '## 4.' not found")
    out = {}
    for line in m.group(1).splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 2 or not cells[0].startswith("`"):
            continue
        names = re.findall(r"`([^`]+)`", cells[0])
        group, first = names[0].split(".", 1)
        keys = [first]
        for n in names[1:]:  # later names are either bare (`sm`) or qualified (`focus.gap`)
            g, _, k = n.rpartition(".")
            if g and g != group:
                raise ValueError(f"table row '{cells[0]}' mixes groups {group} and {g}")
            keys.append(k)
        values = [v.strip() for v in cells[1].split(",")]
        if len(keys) != len(values):
            raise ValueError(f"table row '{cells[0]}': {len(keys)} keys but {len(values)} values")
        for k, v in zip(keys, values):
            if (group, k) in out:
                raise ValueError(f"table lists {group}.{k} twice")
            out[(group, k)] = int(v) if re.fullmatch(r"\d+", v) else v
    return out


def check_docs(model, doc_path):
    errors = []
    table = parse_value_table(Path(doc_path).read_text(encoding="utf-8"))
    for p in sorted(set(model.tokens) | set(table)):
        name = ".".join(p)
        if p not in table:
            errors.append(f"docs: {name} is in the JSON but not in the §4 table")
        elif p not in model.tokens:
            errors.append(f"docs: {name} is in the §4 table but not in the JSON")
        elif table[p] != model.tokens[p]:
            errors.append(f"docs: {name} = {table[p]!r} in the table, {model.tokens[p]!r} in the JSON")
    return errors


def run(json_path, doc_path, out=sys.stdout):
    err = check_input(json_path)
    if err:
        print(f"FAIL input: {err}", file=out)
        return 2
    print("PASS input", file=out)
    try:
        model = read_foundation(json_path)
    except TokenError as e:
        for line in e.errors:
            print(f"FAIL schema: {line}", file=out)
        return 1
    print(f"PASS structure, values, consistency ({len(model.tokens)} tokens, version {model.version})", file=out)
    try:
        errors = check_docs(model, doc_path)
    except (OSError, ValueError) as e:
        print(f"FAIL docs: {e}", file=out)
        return 1
    for line in errors:
        print(f"FAIL {line}", file=out)
    if errors:
        return 1
    print("PASS docs (FOUNDATION-TOKENS.md §4 == JSON)", file=out)
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--json", default=str(DEFAULT_JSON))
    ap.add_argument("--doc", default=str(DEFAULT_DOC))
    a = ap.parse_args(argv)
    return run(a.json, a.doc)


if __name__ == "__main__":
    sys.exit(main())

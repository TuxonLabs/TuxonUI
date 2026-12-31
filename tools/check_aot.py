#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Check that qmlcachegen compiled every binding and function of the library's
QML to C++ (ahead-of-time). Reads the .aotstats files written with
QT_QMLCACHEGEN_ARGUMENTS --verbose.

Usage: check_aot.py BUILD_DIR    Exit 0 = all compiled, 1 = otherwise.
"""
import json
import sys
from pathlib import Path


def main(argv):
    files = sorted(Path(argv[0]).rglob("*.aotstats"))
    if not files:
        print("no .aotstats files found", file=sys.stderr)
        return 1
    total = failed = 0
    for f in files:
        for module in json.loads(f.read_text(encoding="utf-8")):
            for mf in module.get("moduleFiles", []):
                for e in mf.get("entries", []):
                    total += 1
                    if not e.get("codegenSuccessfull"):
                        failed += 1
                        print(f"{f.name}:{e.get('line')}: {e.get('functionName')}: {e.get('errorMessage')}")
        print(f"{f.name}: checked", file=sys.stderr)
    print(f"{total} bindings and functions, {total - failed} compiled to C++, {failed} not compiled")
    return 1 if failed or total == 0 else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

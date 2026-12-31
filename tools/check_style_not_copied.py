#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Check that no QML file of Tuxon.UI.Style is a copy of a Qt Quick Controls
style file (Basic, Fusion, Material, Universal, Imagine, ...): ARCHITECTURE §6.

Each significant line (comments, imports, braces and short lines removed,
whitespace normalised) of a style file is compared with every Qt style file.
A file fails when, against a single Qt file:
  - it shares a run of MAX_RUN or more consecutive significant lines, or
  - more than MAX_SHARE of its significant lines also occur in that file.
Short shared lines are standard API idioms (e.g. the implicitWidth formula of
Qt Quick Templates) and are reported, not hidden.

Usage: check_style_not_copied.py STYLE_DIR QT_CONTROLS_DIR
Exit 0 = no copy found, 1 = possible copy, 2 = usage error.
"""
import re
import sys
from pathlib import Path

MAX_RUN = 5
MAX_SHARE = 0.40
MIN_LEN = 16


def significant(text):
    out = []
    in_block = False
    for raw in text.splitlines():
        line = raw.strip()
        if in_block:
            if "*/" in line:
                in_block = False
            continue
        if line.startswith("/*"):
            in_block = "*/" not in line
            continue
        line = re.sub(r"//.*$", "", line).strip()
        if not line or line.startswith(("import ", "pragma ")) or len(line) < MIN_LEN:
            continue
        out.append(re.sub(r"\s+", " ", line))
    return out


def longest_run(a, b):
    best = 0
    prev = [0] * (len(b) + 1)
    for x in a:
        cur = [0] * (len(b) + 1)
        for j, y in enumerate(b, 1):
            if x == y:
                cur[j] = prev[j - 1] + 1
                best = max(best, cur[j])
        prev = cur
    return best


def main(argv):
    if len(argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    style, qt = Path(argv[0]), Path(argv[1])
    qt_files = {f: significant(f.read_text(encoding="utf-8", errors="replace")) for f in sorted(qt.rglob("*.qml"))}
    if not qt_files:
        print(f"no Qt style files under {qt}", file=sys.stderr)
        return 2
    failed = 0
    for f in sorted(style.glob("*.qml")):
        lines = significant(f.read_text(encoding="utf-8"))
        if not lines:
            continue
        worst = (0, 0.0, None)
        for qf, qlines in qt_files.items():
            qset = set(qlines)
            share = sum(1 for l in lines if l in qset) / len(lines)
            run = longest_run(lines, qlines)
            if (run, share) > worst[:2]:
                worst = (run, share, qf)
        run, share, qf = worst
        bad = run >= MAX_RUN or share > MAX_SHARE
        failed += bad
        rel = qf.relative_to(qt) if qf else "-"
        print(f"{'FAIL' if bad else 'ok  '} {f.name}: {len(lines)} lines; closest {rel}: "
              f"longest shared run {run}, shared lines {share:.0%}")
    print(f"{len(qt_files)} Qt style files compared; {failed} possible copies")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

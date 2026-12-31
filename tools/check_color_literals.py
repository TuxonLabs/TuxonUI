#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Static check K-01: no colour literals in production QML and library C++.

Colours come only from semantic tokens (Color System D-5, D-6). Flagged:
- QML: HEX strings, named colours, Qt.rgba/rgb/hsla/hsva/lighter/darker/tint/
  alpha/color calls;
- C++ (library sources, not the generated token header): QColor built from
  literal numbers or strings, Qt::GlobalColor values.

The single exception is the QML string "transparent": it means "no fill" and
adds no colour value (used by FocusIndicator, which draws only a ring).

Comments are ignored. Usage: check_color_literals.py REPO_ROOT [PATH ...]
Default paths: src, examples. Exit 0 = clean, 1 = findings.
"""
import re
import sys
from pathlib import Path

SVG_COLOR_NAMES = set("""
aliceblue antiquewhite aqua aquamarine azure beige bisque black blanchedalmond blue blueviolet brown
burlywood cadetblue chartreuse chocolate coral cornflowerblue cornsilk crimson cyan darkblue darkcyan
darkgoldenrod darkgray darkgreen darkgrey darkkhaki darkmagenta darkolivegreen darkorange darkorchid
darkred darksalmon darkseagreen darkslateblue darkslategray darkslategrey darkturquoise darkviolet
deeppink deepskyblue dimgray dimgrey dodgerblue firebrick floralwhite forestgreen fuchsia gainsboro
ghostwhite gold goldenrod gray grey green greenyellow honeydew hotpink indianred indigo ivory khaki
lavender lavenderblush lawngreen lemonchiffon lightblue lightcoral lightcyan lightgoldenrodyellow
lightgray lightgreen lightgrey lightpink lightsalmon lightseagreen lightskyblue lightslategray
lightslategrey lightsteelblue lightyellow lime limegreen linen magenta maroon mediumaquamarine
mediumblue mediumorchid mediumpurple mediumseagreen mediumslateblue mediumspringgreen mediumturquoise
mediumvioletred midnightblue mintcream mistyrose moccasin navajowhite navy oldlace olive olivedrab
orange orangered orchid palegoldenrod palegreen paleturquoise palevioletred papayawhip peachpuff peru
pink plum powderblue purple red rosybrown royalblue saddlebrown salmon sandybrown seagreen seashell
sienna silver skyblue slateblue slategray slategrey snow springgreen steelblue tan teal thistle tomato
turquoise violet wheat white whitesmoke yellow yellowgreen
""".split())
ALLOWED_NAMES = {"transparent"}

QML_CALL = re.compile(r"\bQt\.(rgba|rgb|hsla|hsva|lighter|darker|tint|alpha|color)\s*\(")
STRING = re.compile(r"\"([^\"\\]*)\"|'([^'\\]*)'")
HEX = re.compile(r"^#(?:[0-9A-Fa-f]{3}|[0-9A-Fa-f]{4}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")
CPP_PATTERNS = [
    re.compile(r"\bQColor\s*[({]\s*(?:\d|0x|\"|'|Qt::)"),
    re.compile(r"\bQColor::from(?:Rgb|Rgba|RgbF|Hsv|HsvF|Hsl|HslF|Cmyk|String)\s*\(\s*(?:\d|0x|\"|u\"|QStringLiteral|\.)"),
    re.compile(r"\bQt::(?:white|black|red|darkRed|green|darkGreen|blue|darkBlue|cyan|darkCyan|magenta|"
               r"darkMagenta|yellow|darkYellow|gray|darkGray|lightGray|color0|color1|transparent)\b"),
]


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    return [re.sub(r"(^|[^:])//.*$", r"\1", line) for line in text.splitlines()]


def check_qml(path, lines, out):
    for n, line in enumerate(lines, 1):
        if QML_CALL.search(line):
            out.append(f"{path}:{n}: colour function: {line.strip()}")
        for m in STRING.finditer(line):
            s = (m.group(1) if m.group(1) is not None else m.group(2)).strip()
            if HEX.match(s) or (s.lower() in SVG_COLOR_NAMES and s.lower() not in ALLOWED_NAMES):
                out.append(f"{path}:{n}: colour literal {s!r}: {line.strip()}")


def check_cpp(path, lines, out):
    for n, line in enumerate(lines, 1):
        for p in CPP_PATTERNS:
            if p.search(line):
                out.append(f"{path}:{n}: colour literal: {line.strip()}")


def main(argv):
    if not argv:
        print(__doc__, file=sys.stderr)
        return 2
    root = Path(argv[0])
    paths = [root / p for p in (argv[1:] or ["src", "examples", "gallery"])]
    findings, scanned = [], 0
    for base in paths:
        if not base.exists():
            continue
        for f in sorted(base.rglob("*")):
            if f.suffix not in (".qml", ".js", ".cpp", ".h", ".hpp") or "tokens_gen" in f.name:
                continue
            scanned += 1
            lines = strip_comments(f.read_text(encoding="utf-8"))
            (check_qml if f.suffix in (".qml", ".js") else check_cpp)(f.relative_to(root), lines, findings)
    for line in findings:
        print(line)
    print(f"{scanned} files scanned, {len(findings)} colour literals", file=sys.stderr)
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

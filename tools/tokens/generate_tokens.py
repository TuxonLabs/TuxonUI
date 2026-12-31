#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Generate token code for TuxonUI from the JSON sources of truth.

Usage:
  generate_tokens.py --colors COLORS.json --foundation FOUNDATION.json \\
                     --emitter cpp --output OUT

Stage 1 reads and validates both sources (tuxon_tokens.model); any error
stops generation with exit status 1. Stage 2 runs the selected emitter.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from tuxon_tokens import emit_cpp  # noqa: E402
from tuxon_tokens.model import TokenError, read_colors, read_foundation  # noqa: E402

EMITTERS = {
    "cpp": emit_cpp.emit,
}


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--colors", required=True)
    ap.add_argument("--foundation", required=True)
    ap.add_argument("--emitter", choices=sorted(EMITTERS), default="cpp")
    ap.add_argument("--output", required=True)
    args = ap.parse_args(argv)
    try:
        colors = read_colors(args.colors)
        foundation = read_foundation(args.foundation)
    except TokenError as e:
        for line in e.errors:
            print(f"error: {line}", file=sys.stderr)
        return 1
    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    tmp = out.with_suffix(out.suffix + ".tmp")
    with open(tmp, "w", encoding="utf-8") as f:
        EMITTERS[args.emitter](colors, foundation, f)
    tmp.replace(out)
    print(f"generated {len(colors.tokens)} colour tokens ({colors.version}) and "
          f"{len(foundation.tokens)} foundation tokens ({foundation.version}) -> {out}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())

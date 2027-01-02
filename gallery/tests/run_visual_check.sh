#!/bin/sh
# SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Visual regression of TuxonUI Gallery against the controlled references in
# tests/references. The screenshots are taken in a controlled environment:
# offscreen, software renderer, C.UTF-8, a private D-Bus session (no portal:
# the library falls back to Light in System mode), the Adwaita icon theme and
# a Fontconfig file with only Selawik, Noto and DejaVu.
#   run_visual_check.sh GALLERY COMPARE SELAWIK_DIR WORKDIR [--update]
# --update replaces the references with the new screenshots (review them
# before committing).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
gallery=$1 compare=$2 selawik=$3 work=$4
update=${5:-}
case "$work" in /usr*|/opt*|/etc*|/) echo "refusing system path $work" >&2; exit 2;; esac
rm -rf "$work/shots" "$work/diff"
mkdir -p "$work/shots" "$work/fontcache"
cat > "$work/fonts.conf" <<FC
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <dir>$selawik</dir>
  <dir>/usr/share/fonts/truetype/noto</dir>
  <dir>/usr/share/fonts/truetype/dejavu</dir>
  <cachedir>$work/fontcache</cachedir>
</fontconfig>
FC
support=$(cd "$here/../../tests/support" && pwd)
env FONTCONFIG_FILE="$work/fonts.conf" LC_ALL=C.UTF-8 QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
    "$support/run-private.sh" "$support/private-bus.conf" "$gallery" --icon-theme Adwaita --screenshot "$work/shots"
# Window screenshots only (not the full pages): one per page and scheme, and 200% text.
if [ "$update" = "--update" ]; then
    rm -f "$here/references/"*.png
    for f in "$work/shots/"*.png; do
        case "$f" in *-full.png) ;; *) cp "$f" "$here/references/" ;; esac
    done
    echo "references updated: $(ls "$here/references" | wc -l) images"
    exit 0
fi
"$compare" "$here/references" "$work/shots" "$here/masks.json" "$work/diff"

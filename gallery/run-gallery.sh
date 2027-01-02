#!/bin/sh
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Builds TuxonUI and TuxonUI Gallery into a PRIVATE prefix (never a system
# path, no root, nothing copied to the global QML directory) and starts the
# Gallery in the current session.
#
#   gallery/run-gallery.sh [--prefix DIR] [--scale 1.25|1.5|2] [--rebuild] [-- GALLERY_OPTIONS]
#
# --scale sets the real Qt scale for this start only (QT_SCALE_FACTOR).
# Default prefix: ../TuxonUI-gallery-prefix next to the repository.
# JOBS sets the build parallelism (default 4: the compiled QML needs memory).
set -eu
src=$(cd "$(dirname "$0")/.." && pwd)
prefix="$(dirname "$src")/TuxonUI-gallery-prefix"
scale=""
rebuild=0
while [ $# -gt 0 ]; do
  case "$1" in
    --prefix) prefix=$2; shift 2;;
    --scale) scale=$2; shift 2;;
    --rebuild) rebuild=1; shift;;
    --) shift; break;;
    -h|--help) sed -n '5,14p' "$0"; exit 0;;
    *) break;;
  esac
done
case "$prefix" in /usr*|/opt*|/etc*|/) echo "refusing system path $prefix" >&2; exit 2;; esac
gallery="$prefix/bin/tuxonui-gallery"
if [ "$rebuild" = 1 ] || [ ! -x "$gallery" ]; then
  build="$prefix-build"
  cmake -S "$src" -B "$build/lib" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX="$prefix" -DTUXONUI_BUILD_TESTS=OFF
  cmake --build "$build/lib" -j"${JOBS:-2}"
  cmake --install "$build/lib"
  cmake -S "$src/gallery" -B "$build/gallery" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_PREFIX_PATH="$prefix" -DCMAKE_INSTALL_PREFIX="$prefix"
  cmake --build "$build/gallery" -j"${JOBS:-2}"
  cmake --install "$build/gallery"
fi
if [ -n "$scale" ]; then
  export QT_SCALE_FACTOR="$scale"
fi
exec "$gallery" "$@"

#!/bin/sh
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Builds TuxonUI, installs it into a PRIVATE prefix (never a system path),
# builds the install check and the foundation demo against that prefix and runs
# them offscreen on a private D-Bus session. Then builds TuxonUI Gallery
# against the prefix, installs it into the same prefix and saves its pages.
#   run_install_check.sh WORKDIR
set -eu
src=$(cd "$(dirname "$0")/../.." && pwd)
work=$1
case "$work" in /usr*|/opt*|/etc*|/) echo "refusing system path $work" >&2; exit 2;; esac
prefix=$work/prefix
mkdir -p "$work"
cmake -S "$src" -B "$work/build" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX="$prefix" -DTUXONUI_BUILD_TESTS=OFF
cmake --build "$work/build" -j"${JOBS:-2}"
cmake --install "$work/build"
( cd "$prefix" && find . -type f -o -type l | sort ) > "$work/installed-files.txt"
cmake -S "$src/tests/install" -B "$work/build-check" -DCMAKE_PREFIX_PATH="$prefix"
cmake --build "$work/build-check"
cmake -S "$src/examples/foundation-demo" -B "$work/build-demo" -DCMAKE_PREFIX_PATH="$prefix"
cmake --build "$work/build-demo" -j"${JOBS:-2}"
cmake -S "$src/gallery" -B "$work/build-gallery" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_PREFIX_PATH="$prefix" -DCMAKE_INSTALL_PREFIX="$prefix"
cmake --build "$work/build-gallery" -j"${JOBS:-2}"
cmake --install "$work/build-gallery"
libdir=$(cd "$prefix" && ls -d lib*/ | head -n1)
export QML_IMPORT_PATH="$prefix/${libdir}qml" QT_QPA_PLATFORM=offscreen
# The private session hides the user's data directory; this read-only
# Fontconfig file adds the system configuration and the user's own fonts back.
cat > "$work/fonts.conf" <<FC
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<fontconfig>
  <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
  <dir>${XDG_DATA_HOME:-$HOME/.local/share}/fonts</dir>
  <cachedir>$work/fontcache</cachedir>
</fontconfig>
FC
export FONTCONFIG_FILE="$work/fonts.conf"
run="$src/tests/support/run-private.sh $src/tests/support/private-bus.conf"
$run "$work/build-check/install_check"
for m in light dark; do
  $run "$work/build-demo/tuxonui-foundation-demo" --mode $m --screenshot "$work/demo-$m.png"
  $run "$work/build-demo/tuxonui-foundation-demo" --mode $m --tinted-capability --text-scale 2 --screenshot "$work/demo-$m-tinted-200.png"
done
$run "$work/build-demo/tuxonui-foundation-demo" --screenshot "$work/demo-system.png"
# Gallery from the prefix, without QML_IMPORT_PATH: it finds TuxonUI by itself.
mkdir -p "$work/gallery-offscreen"
env -u QML_IMPORT_PATH $run "$prefix/bin/tuxonui-gallery" --screenshot "$work/gallery-offscreen"
test "$(ls "$work/gallery-offscreen" | wc -l)" -eq 48
# Visual regression against the controlled references (M55.4), when Selawik
# is available: the test takes its own screenshots in a controlled environment.
if fc-match -f '%{file}' Selawik | grep -qi selaw; then
  cmake -S "$src/gallery" -B "$work/build-gallery" -DTUXONUI_GALLERY_VISUAL_TEST=ON
  cmake --build "$work/build-gallery" -j"${JOBS:-2}"
  ctest --test-dir "$work/build-gallery" --output-on-failure
else
  echo "visual regression: SKIPPED (Selawik not found)"
fi
echo "install check: PASS"

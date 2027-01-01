#!/bin/sh
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Builds TuxonUI, installs it into a PRIVATE prefix (never a system path),
# builds the install check and the foundation demo against that prefix and runs
# them offscreen on a private D-Bus session.
#   run_install_check.sh WORKDIR
set -eu
src=$(cd "$(dirname "$0")/../.." && pwd)
work=$1
case "$work" in /usr*|/opt*|/etc*|/) echo "refusing system path $work" >&2; exit 2;; esac
prefix=$work/prefix
mkdir -p "$work"
cmake -S "$src" -B "$work/build" -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX="$prefix" -DTUXONUI_BUILD_TESTS=OFF
cmake --build "$work/build" -j8
cmake --install "$work/build"
( cd "$prefix" && find . -type f -o -type l | sort ) > "$work/installed-files.txt"
cmake -S "$src/tests/install" -B "$work/build-check" -DCMAKE_PREFIX_PATH="$prefix"
cmake --build "$work/build-check"
cmake -S "$src/examples/foundation-demo" -B "$work/build-demo" -DCMAKE_PREFIX_PATH="$prefix"
cmake --build "$work/build-demo" -j8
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
echo "install check: PASS"

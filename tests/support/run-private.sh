#!/bin/sh
# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Runs one test on a private session bus, isolated from the user's session:
# own bus, own XDG directories, offscreen platform.
#   run-private.sh BUS_CONFIG COMMAND [ARGS...]
set -eu
conf=$1; shift
TUXONUI_TEST_USER_BUS=${DBUS_SESSION_BUS_ADDRESS:-none}
export TUXONUI_TEST_USER_BUS
unset DBUS_SESSION_BUS_ADDRESS
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
export XDG_CONFIG_HOME="$home/config" XDG_DATA_HOME="$home/data" XDG_CACHE_HOME="$home/cache" \
       XDG_STATE_HOME="$home/state" XDG_RUNTIME_DIR="$home/runtime"
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
export TUXONUI_TEST_PRIVATE_BUS=1 TUXONUI_TEST_HOME="$home"
export QT_QPA_PLATFORM=${QT_QPA_PLATFORM:-offscreen}
exec dbus-run-session --config-file="$conf" -- "$@"

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
import QtQuick

// FocusIndicator: keyboard focus ring (FOUNDATION-TOKENS §6, R-05).
// A ring of focus.width in state.focus, focus.gap outside the edge of the
// target. Show it for keyboard focus only, e.g. `active: control.visualFocus`.
Rectangle {
    id: root

    // Item the ring surrounds; by default the parent.
    property Item target: root.parent
    // Corner radius of the target; the ring keeps the gap around the corners.
    property real targetRadius: 0
    property bool active: false

    readonly property real offset: Theme.foundation.focus.gap + Theme.foundation.focus.width

    visible: root.active && root.target !== null
    x: root.target && root.target !== root.parent ? root.target.x - root.offset : -root.offset
    y: root.target && root.target !== root.parent ? root.target.y - root.offset : -root.offset
    width: (root.target ? root.target.width : 0) + 2 * root.offset
    height: (root.target ? root.target.height : 0) + 2 * root.offset
    radius: root.targetRadius > 0 ? root.targetRadius + root.offset : 0
    // No fill: "transparent" adds no colour value (see tools/check_color_literals.py).
    color: "transparent"
    border.width: Theme.foundation.focus.width
    border.color: Theme.colors.state.focus
    Accessible.ignored: true
}

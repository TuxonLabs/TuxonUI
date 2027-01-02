// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI

// Internal (Tuxon.UI.impl, not API): an outlined status symbol in one colour.
// The outline differs by status as well as the mark inside, so the status is
// not shown by colour alone: success = circle with a check, warning = diamond
// with an exclamation mark, error = circle with a cross, info = circle with
// "i", neutral = an empty ring.
Item {
    id: glyph

    // "success", "warning", "error", "info" or "neutral".
    property string status: "info"
    property real size: Theme.foundation.size.icon
    readonly property color color: {
        const s = Theme.colors.status
        switch (glyph.status) {
        case "success": return s.success.value
        case "warning": return s.warning.value
        case "error": return s.error.value
        case "info": return s.info.value
        }
        return Theme.colors.text.secondary
    }

    implicitWidth: glyph.size
    implicitHeight: glyph.size
    Accessible.ignored: true

    // Circle outline (all but warning).
    Rectangle {
        visible: glyph.status !== "warning"
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: Theme.foundation.focus.width
        border.color: glyph.color
        antialiasing: true
    }
    // Diamond outline: a square turned by 45 degrees that fits the glyph.
    Rectangle {
        visible: glyph.status === "warning"
        width: glyph.width / Math.SQRT2
        height: width
        anchors.centerIn: parent
        rotation: 45
        radius: Theme.foundation.focus.width
        color: "transparent"
        border.width: Theme.foundation.focus.width
        border.color: glyph.color
        antialiasing: true
    }
    Glyph {
        visible: glyph.status !== "neutral"
        anchors.fill: parent
        size: glyph.size
        color: glyph.color
        kind: glyph.status === "success" ? "check"
            : glyph.status === "warning" ? "exclamation"
            : glyph.status === "error" ? "cross" : "info"
    }
}

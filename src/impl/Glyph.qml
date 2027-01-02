// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI

// Internal (Tuxon.UI.impl, not API): a small line glyph drawn from rectangles,
// so that it does not depend on an icon theme, Shapes or Canvas. The shape is
// given in fractions of the glyph size; the line width is focus.width and the
// colour is set by the user (a semantic token).
//
// kind: "check", "dash", "cross", "chevronDown", "chevronUp", "chevronLeft",
// "chevronRight", "search", "exclamation", "info".
Item {
    id: glyph

    property string kind: "check"
    property color color: Theme.colors.text.primary
    property real size: Theme.foundation.size.icon
    property real thickness: Theme.foundation.focus.width

    implicitWidth: glyph.size
    implicitHeight: glyph.size
    Accessible.ignored: true

    // At most two strokes: the points (x1, y1, x2, y2) of stroke n in
    // fractions of the glyph size; an empty list means no stroke.
    function stroke(n: int): list<real> {
        switch (glyph.kind) {
        case "check": return n === 0 ? [0.22, 0.52, 0.42, 0.72] : [0.42, 0.72, 0.78, 0.30]
        case "dash": return n === 0 ? [0.26, 0.5, 0.74, 0.5] : []
        case "cross": return n === 0 ? [0.28, 0.28, 0.72, 0.72] : [0.72, 0.28, 0.28, 0.72]
        case "chevronDown": return n === 0 ? [0.28, 0.40, 0.5, 0.62] : [0.5, 0.62, 0.72, 0.40]
        case "chevronUp": return n === 0 ? [0.28, 0.60, 0.5, 0.38] : [0.5, 0.38, 0.72, 0.60]
        case "chevronRight": return n === 0 ? [0.40, 0.28, 0.62, 0.5] : [0.62, 0.5, 0.40, 0.72]
        case "chevronLeft": return n === 0 ? [0.60, 0.28, 0.38, 0.5] : [0.38, 0.5, 0.60, 0.72]
        case "search": return n === 0 ? [0.60, 0.60, 0.80, 0.80] : []
        case "exclamation": return n === 0 ? [0.5, 0.28, 0.5, 0.56] : []
        case "info": return n === 0 ? [0.5, 0.48, 0.5, 0.72] : []
        }
        return []
    }
    readonly property list<real> first: glyph.stroke(0)
    readonly property list<real> second: glyph.stroke(1)

    GlyphStroke {
        visible: glyph.first.length === 4
        x1: glyph.first.length === 4 ? glyph.first[0] * glyph.width : 0
        y1: glyph.first.length === 4 ? glyph.first[1] * glyph.height : 0
        x2: glyph.first.length === 4 ? glyph.first[2] * glyph.width : 0
        y2: glyph.first.length === 4 ? glyph.first[3] * glyph.height : 0
        thickness: glyph.thickness
        color: glyph.color
    }
    GlyphStroke {
        visible: glyph.second.length === 4
        x1: glyph.second.length === 4 ? glyph.second[0] * glyph.width : 0
        y1: glyph.second.length === 4 ? glyph.second[1] * glyph.height : 0
        x2: glyph.second.length === 4 ? glyph.second[2] * glyph.width : 0
        y2: glyph.second.length === 4 ? glyph.second[3] * glyph.height : 0
        thickness: glyph.thickness
        color: glyph.color
    }

    // Round parts: the lens of "search" and the dots of "exclamation" and "info".
    Rectangle {
        visible: glyph.kind === "search"
        x: 0.18 * glyph.width
        y: 0.18 * glyph.height
        width: 0.46 * glyph.width
        height: width
        radius: width / 2
        color: "transparent"
        border.width: glyph.thickness
        border.color: glyph.color
        antialiasing: true
    }
    Rectangle {
        visible: glyph.kind === "exclamation" || glyph.kind === "info"
        width: glyph.thickness * 1.25
        height: width
        radius: width / 2
        x: glyph.width / 2 - width / 2
        y: (glyph.kind === "info" ? 0.30 : 0.72) * glyph.height - height / 2
        color: glyph.color
        antialiasing: true
    }
}

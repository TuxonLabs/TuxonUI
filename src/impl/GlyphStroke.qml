// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick

// Internal (Tuxon.UI.impl, not API): one stroke of a glyph from (x1, y1) to
// (x2, y2) in the coordinates of the parent, with round caps.
Rectangle {
    id: stroke

    property real x1
    property real y1
    property real x2
    property real y2
    property real thickness: 2

    readonly property real length: Math.sqrt((stroke.x2 - stroke.x1) * (stroke.x2 - stroke.x1)
                                             + (stroke.y2 - stroke.y1) * (stroke.y2 - stroke.y1))

    width: stroke.length + stroke.thickness
    height: stroke.thickness
    radius: stroke.thickness / 2
    x: (stroke.x1 + stroke.x2) / 2 - stroke.width / 2
    y: (stroke.y1 + stroke.y2) / 2 - stroke.height / 2
    // A stroke is symmetric: its angle is needed only modulo 180 degrees.
    rotation: stroke.x2 === stroke.x1 ? 90
            : Math.atan((stroke.y2 - stroke.y1) / (stroke.x2 - stroke.x1)) * 180 / Math.PI
    antialiasing: true
}

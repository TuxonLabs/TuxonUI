// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
import QtQuick

// Separator: a line of border.width in border.default.
Rectangle {
    id: root

    property int orientation: Qt.Horizontal

    implicitWidth: root.orientation === Qt.Horizontal ? 0 : Theme.foundation.border.width
    implicitHeight: root.orientation === Qt.Horizontal ? Theme.foundation.border.width : 0
    color: Theme.colors.border.default
    Accessible.role: Accessible.Separator
}

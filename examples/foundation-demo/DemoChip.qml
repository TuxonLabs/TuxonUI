// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
import QtQuick
import Tuxon.UI

// Demo-only toggle built from foundation items. It is NOT a TuxonUI component
// (the styled Button arrives with the QQC2 style in M55.3).
Item {
    id: chip

    property string text
    property bool checked: false
    signal activated()

    implicitWidth: label.implicitWidth + 2 * Theme.foundation.space.lg
    implicitHeight: Math.max(Theme.foundation.size.standard, label.implicitHeight + 2 * Theme.foundation.space.sm)
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: chip.text
    Accessible.checked: chip.checked
    Keys.onSpacePressed: chip.activated()
    Keys.onReturnPressed: chip.activated()

    Rectangle {
        anchors.fill: parent
        radius: Theme.foundation.radius.item
        color: chip.checked ? Theme.colors.state.selected : (area.containsMouse ? Theme.colors.state.hover : Theme.colors.surface.raised)
        border.width: Theme.foundation.border.width
        border.color: chip.checked ? Theme.colors.accent.primary : Theme.colors.border.default
    }
    Text {
        id: label
        anchors.centerIn: parent
        text: chip.text
        color: Theme.colors.text.primary
        font: Typography.body.font
        lineHeight: Typography.body.lineHeight
        lineHeightMode: Text.FixedHeight
        verticalAlignment: Text.AlignVCenter
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: chip.activated()
    }
    FocusIndicator {
        active: chip.activeFocus
        targetRadius: Theme.foundation.radius.item
    }
}

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl

// MenuItem of Tuxon.UI.Style (COMPONENTS-P1.md §8). The highlighted item
// (pointer or keyboard) has the state.hover layer, the pressed item
// state.pressed; the text stays text.primary (R-10). A checkable item shows a
// check mark, an item with a submenu a chevron, an item with an action its
// shortcut in text.secondary. The mnemonic letter ("&File") is underlined
// and "&&" shows "&".
T.MenuItem {
    id: control

    StyleMetrics { id: metrics }

    // Internal, not API: the shortcut of the action as native text.
    readonly property string _tuxonShortcut: control.action ? MnemonicText.shortcut(control.action.shortcut) : ""
    readonly property real _tuxonMarkSpace: Theme.foundation.size.icon + Theme.foundation.space.sm

    Accessible.name: MnemonicText.plain(control.text)
    font: Typography.body.font
    hoverEnabled: true
    padding: Theme.foundation.space.sm
    leftPadding: Theme.foundation.space.sm + control._tuxonMarkSpace
    rightPadding: Theme.foundation.space.md + (control.subMenu ? control._tuxonMarkSpace : 0)
    spacing: Theme.foundation.space.sm
    icon.width: Theme.foundation.size.icon
    icon.height: Theme.foundation.size.icon

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                             Math.ceil(implicitContentHeight + topPadding + bottomPadding))

    readonly property color _tuxonForeground: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled

    indicator: Glyph {
        visible: control.checkable && control.checked
        x: control.mirrored ? control.width - width - Theme.foundation.space.sm : Theme.foundation.space.sm
        y: (control.height - height) / 2
        kind: "check"
        color: control._tuxonForeground
    }

    arrow: Glyph {
        visible: control.subMenu !== null
        x: control.mirrored ? Theme.foundation.space.sm : control.width - width - Theme.foundation.space.sm
        y: (control.height - height) / 2
        kind: control.mirrored ? "chevronLeft" : "chevronRight"
        color: control._tuxonForeground
    }

    contentItem: Item {
        implicitWidth: (icon.visible ? icon.width + control.spacing : 0) + label.implicitWidth
                       + (shortcut.visible ? Theme.foundation.space.xl + shortcut.implicitWidth : 0)
        implicitHeight: Math.max(icon.visible ? icon.height : 0, label.implicitHeight)

        Icon {
            id: icon
            visible: control.icon.name.length > 0
            name: control.icon.name
            color: control.icon.color.a > 0 ? control.icon.color : control._tuxonForeground
            width: control.icon.width
            height: control.icon.height
            x: control.mirrored ? parent.width - width : 0
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            id: label
            readonly property real start: icon.visible ? icon.width + control.spacing : 0
            x: control.mirrored ? parent.width - label.start - width : label.start
            width: Math.min(implicitWidth, parent.width - label.start - (shortcut.visible ? shortcut.width + Theme.foundation.space.xl : 0))
            anchors.verticalCenter: parent.verticalCenter
            text: MnemonicText.styled(control.text)
            textFormat: Text.StyledText
            font: control.font
            color: control._tuxonForeground
            elide: Text.ElideRight
            lineHeightMode: Text.FixedHeight
            lineHeight: metrics.lineHeightFor(control.font.pixelSize)
        }
        Text {
            id: shortcut
            visible: control._tuxonShortcut.length > 0
            x: control.mirrored ? 0 : parent.width - width
            anchors.verticalCenter: parent.verticalCenter
            text: control._tuxonShortcut
            font: control.font
            color: control.enabled ? Theme.colors.text.secondary : Theme.colors.text.disabled
        }
    }

    background: Item {
        implicitHeight: Theme.foundation.size.standard

        Rectangle {
            anchors.fill: parent
            radius: Theme.foundation.radius.item
            color: Theme.colors.state.hover
            opacity: control.enabled && control.highlighted ? 1 : 0
            visible: opacity > 0
            Behavior on opacity {
                id: hoverFade
                enabled: !Theme.reducedMotion
                NumberAnimation {
                    duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: Theme.foundation.radius.item
            visible: control.enabled && control.down
            color: Theme.colors.state.pressed
        }
    }
}

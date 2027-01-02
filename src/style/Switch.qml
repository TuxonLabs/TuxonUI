// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Switch of Tuxon.UI.Style (COMPONENTS-P1.md §3). Off: a track outlined with
// border.control and a knob in border.control at the start. On: accent track
// and an accent.foreground knob at the end. The position of the knob shows
// the state, not the colour alone. Track 2 x size.icon by size.icon, knob
// size.icon - 2 x space.xs (working values, M55.4-PO-3).
T.Switch {
    id: control

    StyleMetrics { id: metrics }

    Accessible.name: control.text
    font: Typography.body.font
    hoverEnabled: true
    padding: 0
    spacing: Theme.foundation.space.sm

    // Content with padding, at least the background with insets.
    implicitWidth: Math.max(leftPadding + implicitContentWidth + rightPadding,
                            leftInset + implicitBackgroundWidth + rightInset)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                             Math.ceil(implicitContentHeight + topPadding + bottomPadding),
                             topPadding + implicitIndicatorHeight + bottomPadding)

    function _tuxonFill(down: bool, hovered: bool): color {
        const c = Theme.colors
        if (!control.enabled)
            return c.state.disabled
        if (control.checked)
            return down ? c.accent.pressed : hovered ? c.accent.hover : c.accent.primary
        return down ? c.state.pressed : c.state.hover
    }
    readonly property color _tuxonBorder: control.enabled ? Theme.colors.border.control : Theme.colors.border.subtle

    indicator: Item {
        id: track
        implicitWidth: 2 * Theme.foundation.size.icon
        implicitHeight: Theme.foundation.size.icon
        x: control.mirrored ? control.width - control.rightPadding - width : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2

        // Rest: an outlined track when off, an accent track when on.
        Rectangle {
            id: rest
            anchors.fill: parent
            radius: height / 2
            color: control.checked || !control.enabled ? control._tuxonFill(false, false) : "transparent"
            border.width: control.checked && control.enabled ? 0 : Theme.foundation.border.width
            border.color: control._tuxonBorder
        }
        // Hover layer (contract in ButtonBackground.qml): only its opacity is animated.
        Rectangle {
            anchors.fill: parent
            radius: rest.radius
            color: control._tuxonFill(false, true)
            border.width: rest.border.width
            border.color: control._tuxonBorder
            opacity: control.enabled && control.hovered ? 1 : 0
            visible: opacity > 0
            Behavior on opacity {
                id: hoverFade
                enabled: !Theme.reducedMotion
                NumberAnimation {
                    duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                }
            }
        }
        // Pressed: immediate.
        Rectangle {
            anchors.fill: parent
            radius: rest.radius
            visible: control.enabled && control.down
            color: control._tuxonFill(true, false)
            border.width: rest.border.width
            border.color: control._tuxonBorder
        }

        Rectangle {
            id: knob
            readonly property real inset: Theme.foundation.space.xs
            readonly property bool atEnd: control.checked !== control.mirrored
            width: track.height - 2 * knob.inset
            height: width
            radius: width / 2
            y: knob.inset
            x: knob.atEnd ? track.width - knob.inset - width : knob.inset
            color: !control.enabled ? Theme.colors.text.disabled
                 : control.checked ? Theme.colors.accent.foreground : Theme.colors.border.control
            Behavior on x {
                enabled: !Theme.reducedMotion
                NumberAnimation { duration: Theme.foundation.motion.fast; easing.type: Easing.OutCubic }
            }
        }
    }

    // The label leaves room for the indicator on the start side.
    readonly property real _tuxonLabelInset: control.indicator ? control.indicator.width + control.spacing : 0

    contentItem: Text {
        font: control.font
        text: control.text
        leftPadding: control.mirrored ? 0 : control._tuxonLabelInset
        rightPadding: control.mirrored ? control._tuxonLabelInset : 0
        color: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled
        wrapMode: Text.Wrap
        lineHeightMode: Text.FixedHeight
        lineHeight: metrics.lineHeightFor(control.font.pixelSize)
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
    }

    background: Item {
        FocusIndicator {
            targetRadius: Theme.foundation.radius.item
            active: control.visualFocus
        }
    }
}

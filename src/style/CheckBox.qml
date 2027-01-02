// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl

// CheckBox of Tuxon.UI.Style (COMPONENTS-P1.md §2). Off: surface.base with the
// functional boundary border.control (Color System 1.3, D-26). On and
// partially checked: accent fill with a check or a dash in accent.foreground,
// so the state is not shown by colour alone. The box is size.icon (working
// value, M55.4-PO-3); the focus ring surrounds the whole control.
T.CheckBox {
    id: control

    // Partially checked also for assistive technology (Templates report
    // only checked and unchecked).
    Accessible.checkStateMixed: control.checkState === Qt.PartiallyChecked

    StyleMetrics { id: metrics }

    // Internal, not API: checked or partially checked.
    readonly property bool _tuxonOn: control.checkState !== Qt.Unchecked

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
        if (control._tuxonOn)
            return down ? c.accent.pressed : hovered ? c.accent.hover : c.accent.primary
        return down ? c.state.pressed : hovered ? c.state.hover : c.surface.base
    }
    readonly property color _tuxonBorder: control.enabled ? Theme.colors.border.control : Theme.colors.border.subtle
    readonly property bool _tuxonHasBorder: !control.enabled || !control._tuxonOn

    indicator: ButtonBackground {
        id: box
        implicitWidth: Theme.foundation.size.icon
        implicitHeight: Theme.foundation.size.icon
        x: control.mirrored ? control.width - control.rightPadding - width : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2

        hasFill: true
        fillColor: control._tuxonFill(false, false)
        hasBorder: control._tuxonHasBorder
        borderColor: control._tuxonBorder
        hoverFillColor: control._tuxonFill(false, true)
        hoverBorderColor: control._tuxonBorder
        hoverActive: control.enabled && control.hovered
        pressedFillColor: control._tuxonFill(true, false)
        pressedBorderColor: control._tuxonBorder
        pressedActive: control.enabled && control.down

        Glyph {
            anchors.fill: parent
            visible: control._tuxonOn
            kind: control.checkState === Qt.PartiallyChecked ? "dash" : "check"
            size: box.width
            color: control.enabled ? Theme.colors.accent.foreground : Theme.colors.text.disabled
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

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Slider of Tuxon.UI.Style (COMPONENTS-P1.md §4). Track in border.control
// (functional boundary, D-26), filled part and handle in accent; the handle
// has a surface.base outline so it stays visible over the filled part.
// Track space.xs thick, handle size.icon (working values, M55.4-PO-3).
//
// Keyboard: the arrows come from Templates. The style adds Home and End (to
// "from" and "to") and PageUp and PageDown (a page of 10 x stepSize, or a
// tenth of the range without a step), each emitting moved() like the arrows.
T.Slider {
    id: control

    hoverEnabled: true
    padding: Theme.foundation.space.sm

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitHandleHeight + topPadding + bottomPadding)

    readonly property bool _tuxonHorizontal: control.orientation === Qt.Horizontal
    readonly property real _tuxonPage: control.stepSize > 0 ? 10 * control.stepSize : (control.to - control.from) / 10

    function _tuxonMoveTo(v: real) {
        const before = control.value
        control.value = v
        if (control.value !== before)
            control.moved()
    }
    Keys.onPressed: event => {
        if (!control.enabled)
            return
        const lo = Math.min(control.from, control.to)
        const hi = Math.max(control.from, control.to)
        const dir = control.to >= control.from ? 1 : -1
        switch (event.key) {
        case Qt.Key_Home:
            control._tuxonMoveTo(control.from)
            break
        case Qt.Key_End:
            control._tuxonMoveTo(control.to)
            break
        case Qt.Key_PageUp:
            control._tuxonMoveTo(Math.min(hi, Math.max(lo, control.value + dir * control._tuxonPage)))
            break
        case Qt.Key_PageDown:
            control._tuxonMoveTo(Math.min(hi, Math.max(lo, control.value - dir * control._tuxonPage)))
            break
        default:
            return
        }
        event.accepted = true
    }

    handle: Rectangle {
        id: handle
        implicitWidth: Theme.foundation.size.icon
        implicitHeight: Theme.foundation.size.icon
        x: control.leftPadding + (control._tuxonHorizontal
                                  ? control.visualPosition * (control.availableWidth - width)
                                  : (control.availableWidth - width) / 2)
        y: control.topPadding + (control._tuxonHorizontal
                                 ? (control.availableHeight - height) / 2
                                 : control.visualPosition * (control.availableHeight - height))
        radius: width / 2
        color: !control.enabled ? Theme.colors.text.disabled
             : control.pressed ? Theme.colors.accent.pressed
             : control.hovered ? Theme.colors.accent.hover
             : Theme.colors.accent.primary
        border.width: Theme.foundation.border.width
        border.color: Theme.colors.surface.base

        FocusIndicator {
            targetRadius: handle.radius
            active: control.visualFocus
        }
    }

    background: Item {
        implicitWidth: control._tuxonHorizontal ? Theme.foundation.size.standard * 5 : Theme.foundation.size.standard
        implicitHeight: control._tuxonHorizontal ? Theme.foundation.size.standard : Theme.foundation.size.standard * 5
        x: control.leftPadding
        y: control.topPadding
        width: control.availableWidth
        height: control.availableHeight

        // Track between the centres of the handle at both ends.
        Rectangle {
            id: track
            readonly property real thickness: Theme.foundation.space.xs
            readonly property real inset: (control._tuxonHorizontal ? handle.width : handle.height) / 2
            x: control._tuxonHorizontal ? track.inset : (parent.width - track.thickness) / 2
            y: control._tuxonHorizontal ? (parent.height - track.thickness) / 2 : track.inset
            width: control._tuxonHorizontal ? parent.width - 2 * track.inset : track.thickness
            height: control._tuxonHorizontal ? track.thickness : parent.height - 2 * track.inset
            radius: track.thickness / 2
            color: control.enabled ? Theme.colors.border.control : Theme.colors.border.subtle

            // Filled part: from the start (left, or bottom when vertical) to the handle.
            Rectangle {
                // visualPosition is already mirrored: in RTL the start is on the right.
                readonly property real filled: control._tuxonHorizontal
                                               ? (control.mirrored ? 1 - control.visualPosition : control.visualPosition) * track.width
                                               : (1 - control.visualPosition) * track.height
                x: control._tuxonHorizontal && control.mirrored ? track.width - width : 0
                y: control._tuxonHorizontal ? 0 : track.height - height
                width: control._tuxonHorizontal ? filled : track.width
                height: control._tuxonHorizontal ? track.height : filled
                radius: track.radius
                color: control.enabled ? Theme.colors.accent.primary : Theme.colors.text.disabled
            }
        }
    }
}

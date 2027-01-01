// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// TextField of Tuxon.UI.Style (CONTROLS-P0.md §6).
T.TextField {
    id: control

    // Internal, not API: the validator rejects the current text.
    readonly property bool _tuxonInvalid: control.text.length > 0 && !control.acceptableInput
    // Internal, not API: focus from the keyboard (TextField has no visualFocus).
    readonly property bool _tuxonKeyboardFocus: control.activeFocus
        && (control.focusReason === Qt.TabFocusReason || control.focusReason === Qt.BacktabFocusReason
            || control.focusReason === Qt.ShortcutFocusReason)

    font: Typography.body.font
    hoverEnabled: true
    color: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled
    placeholderTextColor: Theme.colors.text.secondary
    selectionColor: Theme.colors.state.selection.background
    selectedTextColor: Theme.colors.state.selection.foreground
    verticalAlignment: TextInput.AlignVCenter
    padding: Theme.foundation.space.sm
    leftPadding: Theme.foundation.space.md
    rightPadding: Theme.foundation.space.md

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding,
                            placeholder.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                             Math.ceil(Math.max(contentHeight, placeholder.implicitHeight)
                                       + topPadding + bottomPadding))


    Text {
        id: placeholder
        x: control.leftPadding
        y: control.topPadding
        width: control.width - control.leftPadding - control.rightPadding
        height: control.height - control.topPadding - control.bottomPadding
        text: control.placeholderText
        font: control.font
        color: control.placeholderTextColor
        verticalAlignment: control.verticalAlignment
        horizontalAlignment: control.effectiveHorizontalAlignment
        elide: Text.ElideRight
        visible: control.length === 0 && control.preeditText.length === 0
                 && (!control.activeFocus || control.horizontalAlignment !== TextInput.AlignHCenter)
        renderType: control.renderType
    }

    background: Item {
        // Width without a layout: working value, CONTROLS-P0.md §6.
        implicitWidth: Theme.foundation.size.standard * 5
        implicitHeight: Theme.foundation.size.standard

        Rectangle {
            id: frame
            anchors.fill: parent
            radius: Theme.foundation.radius.item
            readonly property bool editing: control.activeFocus && !control.readOnly
            color: !control.enabled ? Theme.colors.state.disabled
                 : frame.editing || control.readOnly ? Theme.colors.surface.base
                 : Theme.colors.surface.inset
            border.width: frame.editing || (control._tuxonInvalid && control.enabled)
                          ? Theme.foundation.focus.width : Theme.foundation.border.width
            border.color: !control.enabled ? Theme.colors.border.subtle
                        : control._tuxonInvalid ? Theme.colors.status.error.value
                        : frame.editing ? Theme.colors.border.focus
                        : control.readOnly ? Theme.colors.border.subtle
                        : Theme.colors.border.control
        }

        // Hover: border.control at focus.width on a layer above the frame
        // (Color System 1.3, D-26: the functional boundary must not get
        // lighter on hover, so the border grows instead); only its opacity is
        // animated (contract in ButtonBackground.qml). Not while editing,
        // read-only, invalid or disabled.
        Rectangle {
            anchors.fill: frame
            radius: frame.radius
            color: frame.color
            border.width: Theme.foundation.focus.width
            border.color: Theme.colors.border.control
            opacity: control.enabled && control.hovered && !frame.editing && !control.readOnly && !control._tuxonInvalid ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                id: hoverFade
                enabled: !Theme.reducedMotion
                NumberAnimation {
                    duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                }
            }
        }

        FocusIndicator {
            target: frame
            targetRadius: frame.radius
            active: control._tuxonKeyboardFocus
        }
    }
}

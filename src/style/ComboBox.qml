// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl

// ComboBox of Tuxon.UI.Style (COMPONENTS-P1.md §5). Closed: looks like a
// standard Button (functional boundary border.control) with a chevron;
// editable: looks like a TextField. The list is a popup on surface.overlay
// without dimming (M55.4-PO-2); the current item is a selected row (R-08),
// the highlighted item (pointer or keyboard) has the hover layer.
T.ComboBox {
    id: control

    Accessible.name: control.displayText
    font: Typography.body.font
    hoverEnabled: true
    padding: Theme.foundation.space.sm
    leftPadding: Theme.foundation.space.md
    rightPadding: Theme.foundation.space.md + Theme.foundation.size.icon + Theme.foundation.space.sm
    spacing: Theme.foundation.space.sm

    // Content with padding, at least the background with insets.
    implicitWidth: Math.max(leftPadding + implicitContentWidth + rightPadding,
                            leftInset + implicitBackgroundWidth + rightInset)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                             Math.ceil(implicitContentHeight + topPadding + bottomPadding))

    // The closed control of the non-editable variant has the colours of a
    // standard button (CONTROLS-P0.md §4.1).
    ButtonColors {
        id: colors
        enabled: control.enabled
        down: control.pressed
        hovered: control.hovered
    }

    delegate: ItemDelegate {
        required property int index
        width: ListView.view ? ListView.view.width : implicitWidth
        text: control.textAt(index)
        font: control.font
        checked: control.currentIndex === index
        _tuxonHot: control.highlightedIndex === index
        hoverEnabled: control.hoverEnabled
    }

    indicator: Glyph {
        x: control.mirrored ? Theme.foundation.space.md : control.width - width - Theme.foundation.space.md
        y: (control.height - height) / 2
        kind: "chevronDown"
        size: Theme.foundation.size.icon
        color: control.enabled ? Theme.colors.text.secondary : Theme.colors.text.disabled
    }

    contentItem: T.TextField {
        leftPadding: control.mirrored ? control.rightPadding - control.leftPadding : 0
        rightPadding: 0
        // Templates give the field no implicit size: the text decides it.
        implicitWidth: contentWidth + leftPadding + rightPadding
        implicitHeight: contentHeight + topPadding + bottomPadding
        // Editing only in the editable variant; otherwise it shows displayText.
        enabled: control.editable
        readOnly: control.down
        text: control.editable ? control.editText : control.displayText
        selectByMouse: control.selectTextByMouse
        validator: control.validator
        inputMethodHints: control.inputMethodHints
        autoScroll: control.editable
        font: control.font
        color: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled
        selectionColor: Theme.colors.state.selection.background
        selectedTextColor: Theme.colors.state.selection.foreground
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: control.mirrored ? TextInput.AlignRight : TextInput.AlignLeft
        clip: true
    }

    background: Item {
        // Width without a layout: working value, as TextField (CONTROLS-P0.md §6).
        implicitWidth: Theme.foundation.size.standard * 5
        implicitHeight: Theme.foundation.size.standard

        ButtonBackground {
            anchors.fill: parent
            visible: !control.editable
            hasFill: colors.restHasFill
            fillColor: colors.restFill
            hasBorder: true
            borderColor: colors.restBorder
            hoverFillColor: colors.hoverFill
            hoverBorderColor: colors.hoverBorder
            hoverActive: colors.hoverActive
            pressedFillColor: colors.pressedFill
            pressedBorderColor: colors.pressedBorder
            pressedActive: colors.pressedActive || control.popup.visible
            focusRing: control.visualFocus
        }

        // Editable: the field of TextField (CONTROLS-P0.md §6).
        Rectangle {
            id: frame
            anchors.fill: parent
            visible: control.editable
            radius: Theme.foundation.radius.item
            readonly property bool editing: control.activeFocus
            color: !control.enabled ? Theme.colors.state.disabled
                 : frame.editing ? Theme.colors.surface.base : Theme.colors.surface.inset
            border.width: frame.editing ? Theme.foundation.focus.width : Theme.foundation.border.width
            border.color: !control.enabled ? Theme.colors.border.subtle
                        : frame.editing ? Theme.colors.border.focus : Theme.colors.border.control
        }
        Rectangle {
            anchors.fill: frame
            radius: frame.radius
            color: frame.color
            border.width: Theme.foundation.focus.width
            border.color: Theme.colors.border.control
            opacity: control.editable && control.enabled && control.hovered && !frame.editing ? 1 : 0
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
            active: control.editable && control.visualFocus
        }
    }

    popup: T.Popup {
        y: control.height + Theme.foundation.space.xs
        width: control.width
        height: Math.min(implicitHeight, control.Window.height - topMargin - bottomMargin)
        topMargin: Theme.foundation.space.sm
        bottomMargin: Theme.foundation.space.sm
        padding: Theme.foundation.space.xs
        font: control.font

        implicitHeight: implicitContentHeight + topPadding + bottomPadding

        enter: Transition {
            enabled: !Theme.reducedMotion
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.foundation.motion.fast }
        }
        exit: Transition {
            enabled: !Theme.reducedMotion
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.foundation.motion.fast }
        }

        contentItem: ListView {
            model: control.delegateModel
            // The highlighted item follows the keyboard at once and stays in view.
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            implicitHeight: contentHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            T.ScrollBar.vertical: ScrollBar {}
        }

        background: Rectangle {
            radius: Theme.foundation.radius.card
            color: Theme.colors.surface.overlay
            border.width: Theme.foundation.border.width
            border.color: Theme.colors.border.default
        }
    }
}

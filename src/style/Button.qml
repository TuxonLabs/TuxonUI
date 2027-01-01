// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Button of Tuxon.UI.Style. Variants (CONTROLS-P0.md §4):
// - standard;
// - accent: highlighted: true (main action);
// - destructive: DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole;
// - flat: flat: true.
T.Button {
    id: control

    // Internal, not API: the destructive variant follows the standard button role.
    readonly property bool _tuxonDestructive: T.DialogButtonBox.buttonRole === T.DialogButtonBox.DestructiveRole

    // Accessible name from the text also when a screen reader starts after
    // the control was created (Templates set it only while accessibility is active).
    Accessible.name: control.text
    font: Typography.body.font
    hoverEnabled: true
    padding: Theme.foundation.space.sm
    leftPadding: Theme.foundation.space.lg
    rightPadding: Theme.foundation.space.lg
    spacing: Theme.foundation.space.sm
    icon.width: Theme.foundation.size.icon
    icon.height: Theme.foundation.size.icon

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            Theme.foundation.size.standard)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                            Math.ceil(implicitContentHeight + topPadding + bottomPadding))

    // Enter and Return activate the button like Space (COMPONENTS: Button),
    // also on platforms whose Qt theme lists only Space.
    Keys.onReturnPressed: event => control._tuxonActivate(event)
    Keys.onEnterPressed: event => control._tuxonActivate(event)
    function _tuxonActivate(event: KeyEvent) {
        if (control.enabled) {
            control.click()
            event.accepted = true
        } else {
            event.accepted = false
        }
    }

    ButtonColors {
        id: colors
        enabled: control.enabled
        down: control.down
        hovered: control.hovered
        checked: control.checked
        flat: control.flat
        accent: control.highlighted
        destructive: control._tuxonDestructive
    }

    contentItem: IconLabel {
        id: content
        text: control.text
        font: control.font
        color: colors.foreground
        iconColor: control.icon.color.a > 0 ? control.icon.color : colors.foreground
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        mirrored: control.mirrored
    }

    background: ButtonBackground {
        hasFill: colors.restHasFill
        fillColor: colors.restFill
        hasBorder: colors.hasBorder
        borderColor: colors.restBorder
        hoverActive: colors.hoverActive
        hoverFillColor: colors.hoverFill
        hoverBorderColor: colors.hoverBorder
        pressedActive: colors.pressedActive
        pressedFillColor: colors.pressedFill
        pressedBorderColor: colors.pressedBorder
        focusRing: control.visualFocus
    }
}

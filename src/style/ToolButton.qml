// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ToolButton of Tuxon.UI.Style (CONTROLS-P0.md §5): flat; square when it shows
// only an icon. An icon-only button shows its text as a tool tip and keeps
// it as the accessible name.
T.ToolButton {
    id: control

    readonly property bool _tuxonIconOnly: control.display === T.AbstractButton.IconOnly && content.hasIcon

    // Accessible name from the text also when a screen reader starts after
    // the control was created (Templates set it only while accessibility is active).
    Accessible.name: control.text
    font: Typography.body.font
    hoverEnabled: true
    padding: Theme.foundation.space.sm
    spacing: Theme.foundation.space.sm
    icon.width: Theme.foundation.size.icon
    icon.height: Theme.foundation.size.icon

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            Theme.foundation.size.standard)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                            Math.ceil(implicitContentHeight + topPadding + bottomPadding))

    T.ToolTip.text: control.text
    T.ToolTip.visible: control._tuxonIconOnly && control.text.length > 0 && control.hovered
    T.ToolTip.delay: Application.styleHints.mousePressAndHoldInterval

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
        flat: true
        accent: false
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

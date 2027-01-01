// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI

// Internal (not API): colours of a button in its current state, as listed in
// docs/design-language/components/CONTROLS-P0.md §4 and §5. Every colour is a
// semantic token; "has..." false means the element is not drawn.
QtObject {
    id: colors

    // State of the button, bound by the control.
    property bool enabled: true
    property bool down: false
    property bool hovered: false
    property bool checked: false
    property bool flat: false
    property bool accent: false
    property bool destructive: false

    // Accent fill: highlighted buttons and checked (toggled on) buttons.
    readonly property bool accentFill: colors.enabled && (colors.accent || colors.checked) && !colors.destructive

    // Colours of one interaction state. The background draws the rest state
    // and, above it, a hover layer and a pressed layer (ButtonBackground), so
    // every animation starts from what is on screen.
    function hasFillIn(down: bool, hovered: bool): bool {
        if (!colors.enabled)
            return !colors.flat || colors.checked
        return !colors.flat || colors.accentFill || down || hovered
    }
    function fillIn(down: bool, hovered: bool): color {
        const c = Theme.colors
        if (!colors.enabled)
            return c.state.disabled
        if (colors.accentFill)
            return down ? c.accent.pressed : hovered ? c.accent.hover : c.accent.primary
        if (colors.destructive)
            return down || hovered ? c.status.error.surface : c.surface.base
        if (down)
            return c.state.pressed
        if (hovered)
            return c.state.hover
        return c.surface.base
    }
    // Functional boundary (Color System 1.3, D-26): a standard or
    // destructive button is recognised only by its border, so it uses
    // border.control in every active state; hover and pressed never weaken
    // it (the fill carries the state). Disabled: border.subtle.
    function borderIn(down: bool, hovered: bool): color {
        const c = Theme.colors
        if (!colors.enabled)
            return colors.checked ? c.border.default : c.border.subtle
        if (colors.destructive)
            return down ? c.status.error.value : c.border.control
        return c.border.control
    }

    // Rest, hover and pressed layers. Disabled controls have no hover and
    // pressed layers.
    readonly property bool restHasFill: colors.hasFillIn(false, false)
    readonly property color restFill: colors.fillIn(false, false)
    readonly property color restBorder: colors.borderIn(false, false)
    readonly property bool hoverActive: colors.enabled && colors.hovered
    readonly property color hoverFill: colors.fillIn(false, true)
    readonly property color hoverBorder: colors.borderIn(false, true)
    readonly property bool pressedActive: colors.enabled && colors.down
    readonly property color pressedFill: colors.fillIn(true, false)
    readonly property color pressedBorder: colors.borderIn(true, false)

    // Colours of the current state (what the layers show at rest).
    readonly property bool hasBackground: colors.hasFillIn(colors.down, colors.hovered)
    readonly property color background: colors.fillIn(colors.down, colors.hovered)

    readonly property color foreground: {
        const c = Theme.colors
        if (!colors.enabled)
            return c.text.disabled
        if (colors.accentFill)
            return c.accent.foreground
        if (colors.destructive)
            return c.status.error.value
        return c.text.primary
    }

    readonly property bool hasBorder: {
        if (colors.flat || colors.accent)
            return false
        if (colors.accentFill)
            return false
        return true
    }

    readonly property color border: colors.borderIn(colors.down, colors.hovered)
}

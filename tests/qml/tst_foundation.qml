// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
import QtQuick
import QtTest
import Tuxon.UI

// Foundation items in Light and Dark, switched at run time (K-02, K-10).
TestCase {
    id: tc
    name: "Foundation"
    width: 400
    height: 300
    when: windowShown
    visible: true // TestCase is invisible by default; the items are checked on screen

    Rectangle {
        id: bound
        width: 10
        height: 10
        color: Theme.colors.border.default
    }
    Surface {
        id: surface
        x: 20
        y: 20
        width: 200
        height: 120
        material: Effects.Tinted
        Item {
            id: focusTarget
            x: 10
            y: 10
            width: 60
            height: 30
            FocusIndicator {
                id: ring
                targetRadius: Theme.foundation.radius.item
            }
        }
        Separator {
            id: hsep
            y: 60
            width: 100
        }
        Separator {
            id: vsep
            x: 120
            height: 40
            orientation: Qt.Vertical
        }
        Icon {
            id: icon
            x: 150
            y: 60
            name: "go-home-symbolic"
        }
    }

    function init() {
        failOnWarning(/.*/)
        Theme.mode = Theme.Mode.Light
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
    }

    function test_theme_mode() {
        compare(Theme.resolvedScheme, Theme.Scheme.Light)
        compare(Theme.source, "explicit")
        Theme.mode = Theme.Mode.Dark
        compare(Theme.mode, Theme.Mode.Dark)
        compare(Theme.resolvedScheme, Theme.Scheme.Dark)
        verify(["ok", "no-preference", "source-unavailable", "read-error", "unknown-value"]
               .indexOf(Theme.environmentStatus) >= 0)
        verify(Theme.diagnostics.length > 0)
        compare(Theme.tokensVersion, "1.3.0")
        compare(Theme.foundationTokensVersion, "1.0.0")
        verify(Theme.libraryVersion.length > 0)
    }
    function test_bindings_update() {
        const light = bound.color.toString()
        compare(bound.color, Theme.colors.border.default)
        Theme.mode = Theme.Mode.Dark
        compare(bound.color, Theme.colors.border.default)
        verify(bound.color.toString() !== light)
        Theme.mode = Theme.Mode.Light
        compare(bound.color.toString(), light)
    }
    function test_surface_fallback() {
        // Tinted requested, but no adapter: capability unknown -> Opaque
        compare(Effects.transparencyAllowed, false)
        compare(surface.resolvedMaterial, Effects.Opaque)
        compare(surface.color, Theme.colors.surface.base)
        compare(surface.border.width, 0)
        compare(surface.radius, Theme.foundation.radius.surface)
        Effects.reducedTransparency = true
        compare(Effects.reducedTransparency, true)
        compare(surface.resolvedMaterial, Effects.Opaque)
        Effects.reducedTransparency = false
        Theme.mode = Theme.Mode.Dark
        compare(surface.color, Theme.colors.surface.base)
    }
    function test_focus_indicator() {
        compare(ring.visible, false)
        ring.active = true
        compare(ring.visible, true)
        const off = Theme.foundation.focus.gap + Theme.foundation.focus.width
        compare(ring.x, -off)
        compare(ring.width, focusTarget.width + 2 * off)
        compare(ring.height, focusTarget.height + 2 * off)
        compare(ring.border.width, Theme.foundation.focus.width)
        compare(ring.border.color, Theme.colors.state.focus)
        compare(ring.radius, Theme.foundation.radius.item + off)
        Theme.mode = Theme.Mode.Dark
        compare(ring.border.color, Theme.colors.state.focus)
        ring.active = false
    }
    function test_separator() {
        compare(hsep.height, Theme.foundation.border.width)
        compare(vsep.width, Theme.foundation.border.width)
        compare(hsep.color, Theme.colors.border.default)
        Theme.mode = Theme.Mode.Dark
        compare(vsep.color, Theme.colors.border.default)
    }
    function test_icon() {
        compare(icon.width, Theme.foundation.size.icon)
        compare(icon.height, Theme.foundation.size.icon)
        verify(icon.valid, "go-home-symbolic from the icon theme")
        compare(icon.color, Theme.colors.text.primary)
        Theme.mode = Theme.Mode.Dark
        compare(icon.color, Theme.colors.text.primary)
        const img = grabImage(icon)
        let painted = 0
        for (let x = 0; x < img.width; ++x)
            for (let y = 0; y < img.height; ++y)
                if (img.pixel(x, y).a > 0) ++painted
        verify(painted > 0, "the icon is drawn")
        icon.color = Theme.colors.accent.text
        compare(icon.color, Theme.colors.accent.text)
        icon.color = undefined // reset: follows text.primary again
        compare(icon.color, Theme.colors.text.primary)
        icon.name = "no-such-icon-tuxonui"
        compare(icon.valid, false)
        icon.name = "go-home-symbolic"
    }
    function test_typography_qml() {
        compare(Typography.body.pixelSize, 14)
        compare(Typography.heading.weight, 600)
        compare(Typography.title.lineHeight, 36)
        Theme.textScale = 2.0
        compare(Typography.body.pixelSize, 28)
        compare(Typography.body.font.pixelSize, 28)
        Theme.textScale = 1.0
        verify(["primary", "fallback", "system"].indexOf(Typography.familyStatus) >= 0)
    }
    function test_reduced_motion() {
        compare(Theme.reducedMotion, false)
        Theme.reducedMotion = true
        compare(Theme.reducedMotion, true)
        Theme.reducedMotion = false
    }
}

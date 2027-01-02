// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// State matrix of Button, ToolButton and ItemDelegate (P0) and of the
// CheckBox and Switch indicators (P1, COMPONENTS-P1.md §2, §3)
// on a white surface (surface.base) and in a side navigation
// (background.secondary), Light and Dark. Colours are sampled on the
// rendered window. Checks that normal, hover, pressed, selected, focused and
// disabled stay distinct, that the selection mark and the focus ring are
// drawn, and the contrast of text and indicators on the state fills.
TestCase {
    id: tc
    name: "StateMatrix"
    width: 700
    height: 380
    visible: true
    when: windowShown

    Row {
        Rectangle {
            id: white
            width: 340; height: 380
            color: Theme.colors.surface.base
            Button { id: wButton; x: 20; y: 20; text: "Zapisz" }
            ToolButton { id: wTool; x: 160; y: 20; text: "Odśwież" }
            ItemDelegate { id: wRow; x: 0; y: 80; width: 300; text: "Dokumenty" }
            ItemDelegate { id: wSel; x: 0; y: 130; width: 300; text: "Obrazy"; highlighted: true }
            Button { id: wOff; x: 20; y: 190; text: "Nieaktywny"; enabled: false }
            CheckBox { id: wCheck; x: 20; y: 250; text: "Pole" }
            Switch { id: wSwitch; x: 20; y: 310; text: "Przełącznik" }
        }
        Rectangle {
            id: nav
            width: 340; height: 380
            color: Theme.colors.background.secondary
            Button { id: nButton; x: 20; y: 20; text: "Zapisz" }
            ToolButton { id: nTool; x: 160; y: 20; text: "Odśwież" }
            ItemDelegate { id: nRow; x: 0; y: 80; width: 300; text: "Dokumenty" }
            ItemDelegate { id: nSel; x: 0; y: 130; width: 300; text: "Obrazy"; highlighted: true }
            ItemDelegate { id: nOff; x: 0; y: 190; width: 300; text: "Nieaktywny"; enabled: false }
            CheckBox { id: nCheck; x: 20; y: 250; text: "Pole" }
            Switch { id: nSwitch; x: 20; y: 310; text: "Przełącznik" }
        }
    }

    function lum(c) {
        const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b)
    }
    function cr(a, b) {
        const x = lum(a), y = lum(b)
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05)
    }
    function same(a, b) {
        return Math.max(Math.abs(a.r - b.r), Math.abs(a.g - b.g), Math.abs(a.b - b.b)) * 255 <= 2
    }
    function hex(c) { return c.toString().toUpperCase() }
    // One grab per state: px() reads the last grab. grabImage() renders
    // the window synchronously, so the test only processes pending events
    // before it and does not wait for a frame: waitForRendering() waits
    // its full 5 s when nothing repaints (a disabled control under the
    // mouse), which made test_disabled take about 55 s per row.
    property var shot: null
    function settle() { wait(0) }
    function snap() { tc.shot = grabImage(tc) }
    function px(c, x, y) {
        const p = c.mapToItem(tc, x, y)
        return tc.shot.pixel(Math.round(p.x), Math.round(p.y))
    }
    // Background point of the control, away from its text and icon.
    function fillOf(c) {
        return (c instanceof ItemDelegate) ? px(c, c.width - 14, c.height / 2) : px(c, 3, c.height / 2)
    }
    function markOf(c) {
        return px(c, Theme.foundation.space.xs + 1, c.height / 2)
    }
    function apply(c, s) {
        mouseMove(tc, tc.width - 1, tc.height - 1)
        c.focus = false
        if (s.indexOf("focus") >= 0)
            c.forceActiveFocus(Qt.TabFocusReason)
        if (s.indexOf("hover") >= 0 || s.indexOf("pressed") >= 0)
            mouseMove(c, c.width / 2, c.height / 2)
        if (s.indexOf("pressed") >= 0)
            mousePress(c, c.width / 2, c.height / 2)
        settle()
    }
    function release(c, s) {
        if (s.indexOf("pressed") >= 0)
            mouseRelease(c, c.width / 2, c.height / 2)
        tc.forceActiveFocus()
        mouseMove(tc, tc.width - 1, tc.height - 1)
        settle()
    }
    function stateColours(c, states) {
        const out = {}
        for (const s of states) {
            apply(c, s)
            snap()
            out[s] = { fill: fillOf(c), mark: markOf(c) }
            release(c, s)
        }
        return out
    }

    function initTestCase() {
        Theme.reducedMotion = true
    }
    function init() {
        failOnWarning(/.*/)
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
        Theme.reducedMotion = false
    }

    function test_matrix_data() {
        const rows = []
        for (const mode of ["light", "dark"])
            for (const bg of ["white", "nav"])
                for (const kind of ["Button", "ToolButton", "ItemDelegate"])
                    rows.push({ tag: kind + " " + bg + " " + mode, mode, bg, kind })
        return rows
    }
    function test_matrix(data) {
        Theme.mode = data.mode === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
        settle()
        const set = data.bg === "white" ? { Button: wButton, ToolButton: wTool, ItemDelegate: wRow }
                                        : { Button: nButton, ToolButton: nTool, ItemDelegate: nRow }
        const c = set[data.kind]
        const k = stateColours(c, ["normal", "hover", "pressed", "focus", "focus+hover"])
        const fg = Theme.colors.text.primary
        const surface = data.bg === "white" ? Theme.colors.surface.base : Theme.colors.background.secondary
        console.log("STATE", data.tag, "normal", hex(k.normal.fill), "hover", hex(k.hover.fill), "pressed", hex(k.pressed.fill),
                    "| hover/surface", cr(k.hover.fill, surface).toFixed(2), "pressed/surface", cr(k.pressed.fill, surface).toFixed(2),
                    "hover/pressed", cr(k.hover.fill, k.pressed.fill).toFixed(2),
                    "| text on hover", cr(fg, k.hover.fill).toFixed(2), "on pressed", cr(fg, k.pressed.fill).toFixed(2))
        verify(!same(k.normal.fill, k.hover.fill), "hover differs from normal")
        verify(!same(k.hover.fill, k.pressed.fill), "pressed differs from hover")
        verify(same(k.hover.fill, Theme.colors.state.hover), "hover uses state.hover: " + hex(k.hover.fill))
        verify(same(k.pressed.fill, Theme.colors.state.pressed), "pressed uses state.pressed: " + hex(k.pressed.fill))
        verify(same(k["focus+hover"].fill, k.hover.fill), "focus keeps the hover fill")
        verify(cr(fg, k.hover.fill) >= 4.5, "text on hover " + cr(fg, k.hover.fill).toFixed(2))
        verify(cr(fg, k.pressed.fill) >= 4.5, "text on pressed " + cr(fg, k.pressed.fill).toFixed(2))
    }

    // Focus ring: drawn while hovered and pressed; contrast with what is
    // under it (around a button: the surface; inside a row: the row fill).
    function test_focusRing_data() {
        return [ { tag: "light", mode: "light" }, { tag: "dark", mode: "dark" } ]
    }
    function test_focusRing(data) {
        Theme.mode = data.mode === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
        const ring = Theme.colors.state.focus           // around a button, on the surface
        const rowRing = Theme.colors.state.indicator    // inside a row, on the row fill
        const off = Theme.foundation.focus.gap + Theme.foundation.focus.width
        const low = []
        for (const s of ["focus", "focus+hover", "focus+pressed"]) {
            apply(wButton, s)
            snap()
            const b = px(wButton, -off + Theme.foundation.focus.width / 2, wButton.height / 2)
            release(wButton, s)
            verify(same(b, ring), "Button " + s + ": ring drawn " + hex(b))
            apply(nRow, s)
            snap()
            const r = px(nRow, Theme.foundation.space.xs + Theme.foundation.focus.width / 2, nRow.height / 2)
            const under = fillOf(nRow)
            release(nRow, s)
            verify(same(r, rowRing), "ItemDelegate " + s + ": ring drawn " + hex(r))
            const v = cr(rowRing, under)
            console.log("RING", data.mode, "ItemDelegate", s, "ring", hex(rowRing), "on", hex(under), v.toFixed(2), v >= 3 ? "PASS" : "FAIL", ">=3")
            if (v < 3)
                low.push(s + " " + v.toFixed(2))
        }
        verify(low.length === 0, "focus ring inside a row below 3:1: " + low.join(", "))
    }

    // Selection: the row keeps its mark in every state; hover and pressed
    // differ from selected.
    function test_selection_data() {
        return [ { tag: "white light", mode: "light", bg: "white" }, { tag: "nav light", mode: "light", bg: "nav" },
                 { tag: "white dark", mode: "dark", bg: "white" }, { tag: "nav dark", mode: "dark", bg: "nav" } ]
    }
    function test_selection(data) {
        Theme.mode = data.mode === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
        const c = data.bg === "white" ? wSel : nSel
        const k = stateColours(c, ["normal", "hover", "pressed"])
        const mark = Theme.colors.state.indicator
        verify(same(k.normal.fill, Theme.colors.state.selected), "selected fill " + hex(k.normal.fill))
        verify(!same(k.hover.fill, k.normal.fill), "hover differs from selected")
        verify(!same(k.pressed.fill, k.hover.fill), "pressed differs from hover")
        const low = []
        for (const s of ["normal", "hover", "pressed"]) {
            verify(same(k[s].mark, mark), "mark drawn in " + s + ": " + hex(k[s].mark))
            const v = cr(mark, k[s].fill)
            console.log("MARK", data.tag, "selected+" + s, hex(mark), "on", hex(k[s].fill), v.toFixed(2), v >= 3 ? "PASS" : "FAIL", ">=3")
            if (v < 3)
                low.push(s + " " + v.toFixed(2))
        }
        verify(low.length === 0, "selection mark below 3:1: " + low.join(", "))
    }

    // Disabled controls: no hover and no pressed.
    function test_disabled_data() {
        return [ { tag: "light", mode: "light" }, { tag: "dark", mode: "dark" } ]
    }
    function test_disabled(data) {
        Theme.mode = data.mode === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
        for (const c of [wOff, nOff]) {
            const k = stateColours(c, ["normal", "hover", "pressed"])
            verify(same(k.normal.fill, Theme.colors.state.disabled) || c === nOff, c.text + " disabled fill " + hex(k.normal.fill))
            verify(same(k.hover.fill, k.normal.fill), c.text + ": hover on a disabled control")
            verify(same(k.pressed.fill, k.normal.fill), c.text + ": pressed on a disabled control")
        }
    }

    // P1 indicators: the fill of the CheckBox box (top middle, away from the
    // glyph) and of the Switch track (the end away from the knob), in every
    // state, checked and unchecked, enabled and disabled.
    function indicatorFill(c) {
        const ind = c.indicator
        if (c instanceof Switch) {
            const x = c.checked !== c.mirrored ? ind.height / 2 : ind.width - ind.height / 2
            return px(ind, x, ind.height / 2)
        }
        return px(ind, ind.width / 2, 3)
    }
    function indicatorStates(c, checked) {
        const out = {}
        for (const st of ["normal", "hover", "pressed"]) {
            c.checked = checked
            apply(c, st)
            snap()
            out[st] = indicatorFill(c)
            release(c, st)
            c.checked = checked   // a click toggles the control
        }
        return out
    }
    function test_p1Indicators_data() {
        const rows = []
        for (const mode of ["light", "dark"])
            for (const bg of ["white", "nav"])
                for (const kind of ["CheckBox", "Switch"])
                    rows.push({ tag: kind + " " + bg + " " + mode, mode, bg, kind })
        return rows
    }
    function test_p1Indicators(data) {
        Theme.mode = data.mode === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
        settle()
        const c = data.kind === "CheckBox" ? (data.bg === "white" ? wCheck : nCheck)
                                           : (data.bg === "white" ? wSwitch : nSwitch)
        const t = Theme.colors
        const under = data.bg === "white" ? t.surface.base : t.background.secondary
        // Off: CheckBox box surface.base; Switch track without a fill.
        const offRest = data.kind === "CheckBox" ? t.surface.base : under
        const off = indicatorStates(c, false)
        const on = indicatorStates(c, true)
        console.log("P1STATE", data.tag, "off", hex(off.normal), hex(off.hover), hex(off.pressed),
                    "on", hex(on.normal), hex(on.hover), hex(on.pressed))
        verify(same(off.normal, offRest), "off rest " + hex(off.normal))
        verify(same(off.hover, t.state.hover), "off hover uses state.hover: " + hex(off.hover))
        verify(same(off.pressed, t.state.pressed), "off pressed uses state.pressed: " + hex(off.pressed))
        verify(same(on.normal, t.accent.primary), "on rest uses accent.primary: " + hex(on.normal))
        verify(same(on.hover, t.accent.hover), "on hover uses accent.hover: " + hex(on.hover))
        verify(same(on.pressed, t.accent.pressed), "on pressed uses accent.pressed: " + hex(on.pressed))
        for (const k of [off, on]) {
            verify(!same(k.normal, k.hover), "hover differs from normal")
            verify(!same(k.hover, k.pressed), "pressed differs from hover")
        }
        verify(!same(off.normal, on.normal), "checked differs from unchecked")
        // Disabled: state.disabled in both states, no hover and no pressed.
        c.enabled = false
        for (const checked of [false, true]) {
            const d = indicatorStates(c, checked)
            verify(same(d.normal, t.state.disabled), "disabled fill " + hex(d.normal))
            verify(same(d.hover, d.normal), "hover on a disabled control")
            verify(same(d.pressed, d.normal), "pressed on a disabled control")
        }
        c.enabled = true
        c.checked = false
    }
}

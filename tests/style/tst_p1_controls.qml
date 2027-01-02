// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// Tests of the P1 controls of Tuxon.UI.Style (M55.4). Expected colours come
// from the state → token tables of
// docs/design-language/components/COMPONENTS-P1.md, written here
// independently of the style code, and are MEASURED on the rendered controls
// (software renderer, offscreen).
TestCase {
    id: tc
    name: "P1Controls"
    width: 800
    height: 600
    visible: true
    when: windowShown

    Rectangle {
        id: stage
        anchors.fill: parent
        color: Theme.colors.surface.base
    }

    // --- helpers (as in tst_style.qml) ------------------------------------------

    function tok(path) {
        let node = Theme.colors
        for (const part of path.split("."))
            node = node[part]
        return node
    }
    function lin(v) {
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
    }
    function luminance(c) {
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }
    function contrast(a, b) {
        const la = luminance(a), lb = luminance(b)
        return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05)
    }
    function near(a, b, tolerance) {
        const t = (tolerance === undefined ? 2 : tolerance) / 255
        return Math.abs(a.r - b.r) <= t && Math.abs(a.g - b.g) <= t && Math.abs(a.b - b.b) <= t
    }
    function hex(c) {
        return c.toString().toUpperCase()
    }
    function verifyColor(actual, expected, what, tolerance) {
        verify(near(actual, expected, tolerance), what + ": rendered " + hex(actual) + ", expected " + hex(expected))
    }
    function strongestPixel(image, rect, bg) {
        let best = bg, bestRatio = 1
        for (let y = Math.max(0, Math.floor(rect.y)); y < Math.min(image.height, rect.y + rect.height); ++y) {
            for (let x = Math.max(0, Math.floor(rect.x)); x < Math.min(image.width, rect.x + rect.width); ++x) {
                const p = image.pixel(x, y)
                const r = contrast(p, bg)
                if (r > bestRatio) {
                    bestRatio = r
                    best = p
                }
            }
        }
        return best
    }
    function report(control, state, fg, bg, ratio, threshold) {
        console.log("CONTRAST", control, Theme.resolvedScheme === Theme.Scheme.Dark ? "dark" : "light", state,
                    hex(fg), "on", hex(bg), ratio.toFixed(2), ratio >= threshold ? "PASS" : "FAIL", ">=" + threshold)
    }
    function setScheme(scheme) {
        Theme.mode = scheme === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
    }
    // Position of an item in stage coordinates.
    function at(item, x, y) {
        return item.mapToItem(stage, x, y)
    }
    function applyState(control, state) {
        if (state === "disabled")
            control.enabled = false
        if (state === "hover" || state === "pressed")
            mouseMove(control, control.width / 2, control.height / 2)
        if (state === "pressed")
            mousePress(control, control.width / 2, control.height / 2)
        if (state === "focus")
            control.forceActiveFocus(Qt.TabFocusReason)
        wait(0)
    }
    function releaseState(control, state) {
        if (state === "pressed")
            mouseRelease(control, control.width / 2, control.height / 2)
        mouseMove(stage, 1, 1)
    }

    readonly property var boundarySurfaces: ["background.primary", "background.secondary", "surface.base",
                                             "surface.raised", "surface.inset", "surface.overlay"]

    function initTestCase() {
        Theme.reducedMotion = true
    }
    function init() {
        failOnWarning(/.*/)
        Theme.textScale = 1.0
        Theme.mode = Theme.Mode.Light
        stage.color = Qt.binding(() => Theme.colors.surface.base)
        mouseMove(stage, 1, 1)
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
        Theme.textScale = 1.0
    }

    Component { id: signalSpy; SignalSpy {} }
    Component { id: checkBoxComponent; CheckBox { x: 40; y: 40; text: "Pole wyboru żółć" } }
    Component { id: switchComponent; Switch { x: 40; y: 40; text: "Przełącznik" } }
    Component { id: sliderComponent; Slider { x: 40; y: 40; width: 240; from: 0; to: 100; stepSize: 1; value: 50 } }
    Component {
        id: comboComponent
        ComboBox { x: 40; y: 40; width: 220; model: ["Pierwsza", "Druga", "Trzecia", "Czwarta"] }
    }

    // --- creation -------------------------------------------------------------------

    function test_01_creation_data() {
        return [
            { tag: "CheckBox", component: checkBoxComponent },
            { tag: "Switch", component: switchComponent },
            { tag: "Slider", component: sliderComponent },
            { tag: "ComboBox", component: comboComponent }
        ]
    }
    function test_01_creation(data) {
        const c = createTemporaryObject(data.component, stage)
        verify(c, data.tag + " created")
        verify(String(c).indexOf(data.tag) === 0, String(c) + " comes from the TuxonUI style")
        verify(c.implicitHeight >= Theme.foundation.size.standard, "minimum height " + c.implicitHeight)
    }

    // --- CheckBox ------------------------------------------------------------------------

    // state: [box fill, box border ("" = none), glyph ("" = none)]
    readonly property var checkBoxTable: ({
        "off-normal": ["surface.base", "border.control", ""],
        "off-hover": ["state.hover", "border.control", ""],
        "off-pressed": ["state.pressed", "border.control", ""],
        "off-disabled": ["state.disabled", "border.subtle", ""],
        "on-normal": ["accent.primary", "", "accent.foreground"],
        "on-hover": ["accent.hover", "", "accent.foreground"],
        "on-pressed": ["accent.pressed", "", "accent.foreground"],
        "on-disabled": ["state.disabled", "border.subtle", "text.disabled"],
        "partial-normal": ["accent.primary", "", "accent.foreground"]
    })
    function test_10_checkBox_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const key of Object.keys(tc.checkBoxTable))
                rows.push({ tag: key + "-" + scheme, scheme, key })
        return rows
    }
    function test_10_checkBox(data) {
        setScheme(data.scheme)
        const [check, state] = data.key.split("-")
        const props = {}
        if (check === "on")
            props.checked = true
        if (check === "partial") {
            props.tristate = true
            props.checkState = Qt.PartiallyChecked
        }
        const c = createTemporaryObject(checkBoxComponent, stage, props)
        applyState(c, state)
        const box = c.indicator
        const o = at(box, 0, 0)
        const image = grabImage(stage)
        const [fillTok, borderTok, glyphTok] = tc.checkBoxTable[data.key]
        // Fill: inside the border, above the glyph (glyphs start at 0.22 of the box).
        const fill = image.pixel(o.x + box.width / 2, o.y + 3)
        const edge = image.pixel(o.x, o.y + box.height / 2)
        releaseState(c, state)
        verifyColor(fill, tok(fillTok), "box fill")
        verifyColor(edge, tok(borderTok.length > 0 ? borderTok : fillTok), "box edge")
        if (glyphTok.length > 0) {
            const mark = strongestPixel(image, Qt.rect(o.x + 3, o.y + 3, box.width - 6, box.height - 6), fill)
            verifyColor(mark, tok(glyphTok), "check mark", 24)
            if (state !== "disabled") {
                const ratio = contrast(mark, fill)
                report("CheckBox", data.key + " mark", mark, fill, ratio, 3)
                verify(ratio >= 3, "mark contrast " + ratio.toFixed(2))
            }
        } else {
            const none = strongestPixel(image, Qt.rect(o.x + 3, o.y + 3, box.width - 6, box.height - 6), fill)
            verify(contrast(none, fill) < 1.1, "no mark when unchecked")
        }
        // The label: text.primary, text.disabled when disabled.
        const label = strongestPixel(image, Qt.rect(at(c.contentItem, 0, 0).x + c.contentItem.leftPadding, o.y,
                                                    c.contentItem.contentWidth, box.height), tok("surface.base"))
        verifyColor(label, tok(state === "disabled" ? "text.disabled" : "text.primary"), "label", 24)
    }

    function test_11_checkBoxKeyboardAndTristate() {
        const c = createTemporaryObject(checkBoxComponent, stage, { tristate: true })
        const spy = createTemporaryObject(signalSpy, tc, { target: c, signalName: "clicked" })
        c.forceActiveFocus(Qt.TabFocusReason)
        verify(c.visualFocus, "keyboard focus")
        keyClick(Qt.Key_Space)
        compare(c.checkState, Qt.PartiallyChecked, "Space: unchecked → partially checked")
        keyClick(Qt.Key_Space)
        compare(c.checkState, Qt.Checked, "Space: partially → checked")
        keyClick(Qt.Key_Space)
        compare(c.checkState, Qt.Unchecked, "Space: checked → unchecked")
        compare(spy.count, 3)
        mouseClick(c)
        compare(c.checkState, Qt.PartiallyChecked, "mouse")
        // The focus ring surrounds the whole control (focus.gap outside).
        const image = grabImage(stage)
        const ringOffset = Theme.foundation.focus.gap + Theme.foundation.focus.width / 2
        verifyColor(image.pixel(c.x + c.width / 2, c.y - ringOffset), tok("state.focus"), "focus ring above the control", 24)
    }

    // --- Switch -----------------------------------------------------------------------------

    function test_20_switch_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const state of ["normal", "hover", "pressed", "disabled"])
                for (const on of [false, true])
                    rows.push({ tag: [on ? "on" : "off", state, scheme].join("-"), scheme, state, on })
        return rows
    }
    function test_20_switch(data) {
        setScheme(data.scheme)
        const c = createTemporaryObject(switchComponent, stage, { checked: data.on })
        applyState(c, data.state)
        const track = c.indicator
        const o = at(track, 0, 0)
        const image = grabImage(stage)
        const knob = track.children[track.children.length - 1]
        // The knob sits at the end when on (LTR) and at the start when off
        // (checked before a release toggles the switch).
        if (data.on)
            verify(knob.x > track.width / 2, "knob at the end: " + knob.x)
        else
            verify(knob.x + knob.width < track.width / 2, "knob at the start: " + knob.x)
        const knobColor = image.pixel(o.x + knob.x + knob.width / 2, o.y + knob.y + knob.height / 2)
        releaseState(c, data.state)
        // Boundary: the straight top edge of the track (the round ends are antialiased).
        const edge = image.pixel(o.x + track.width / 2, o.y)
        // Track fill between the knob and the far end.
        const fillX = data.on ? o.x + Theme.foundation.space.sm : o.x + track.width - Theme.foundation.space.sm
        const fill = image.pixel(fillX, o.y + track.height / 2)
        if (data.state === "disabled") {
            verifyColor(fill, tok("state.disabled"), "track fill")
            verifyColor(edge, tok("border.subtle"), "track edge")
            verifyColor(knobColor, tok("text.disabled"), "knob")
            return
        }
        if (data.on) {
            const expected = data.state === "pressed" ? "accent.pressed" : data.state === "hover" ? "accent.hover" : "accent.primary"
            verifyColor(fill, tok(expected), "track fill")
            verifyColor(knobColor, tok("accent.foreground"), "knob")
            const ratio = contrast(knobColor, fill)
            report("Switch", data.state + " knob on", knobColor, fill, ratio, 3)
            verify(ratio >= 3, "knob contrast " + ratio.toFixed(2))
        } else {
            const expected = data.state === "pressed" ? "state.pressed" : data.state === "hover" ? "state.hover" : "surface.base"
            verifyColor(fill, tok(expected), "track fill (rest: the surface shows through)")
            verifyColor(edge, tok("border.control"), "track boundary")
            verifyColor(knobColor, tok("border.control"), "knob")
        }
    }

    function test_21_switchKeyboardAndMirror() {
        const c = createTemporaryObject(switchComponent, stage)
        c.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        verify(c.checked, "Space switches on")
        keyClick(Qt.Key_Space)
        verify(!c.checked, "Space switches off")
        mouseClick(c)
        verify(c.checked, "mouse")
        // Right to left: the "on" knob is at the start edge of the track.
        c.LayoutMirroring.enabled = true
        wait(0)
        const track = c.indicator
        const knob = track.children[track.children.length - 1]
        verify(knob.x + knob.width < track.width / 2, "RTL: on = knob on the left")
        verify(track.x > c.width - track.width - 1, "RTL: indicator on the right")
    }

    // --- Slider -------------------------------------------------------------------------------

    function test_30_sliderKeyboard() {
        const c = createTemporaryObject(sliderComponent, stage)
        const moved = createTemporaryObject(signalSpy, tc, { target: c, signalName: "moved" })
        c.forceActiveFocus(Qt.TabFocusReason)
        verify(c.visualFocus)
        keyClick(Qt.Key_Right)
        compare(c.value, 51, "→ one step")
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Left)
        compare(c.value, 49, "← one step")
        keyClick(Qt.Key_PageUp)
        compare(c.value, 59, "PageUp = 10 steps")
        keyClick(Qt.Key_PageDown)
        keyClick(Qt.Key_PageDown)
        compare(c.value, 39, "PageDown = 10 steps")
        keyClick(Qt.Key_End)
        compare(c.value, 100, "End = to")
        keyClick(Qt.Key_PageUp)
        compare(c.value, 100, "PageUp stops at the end")
        keyClick(Qt.Key_Home)
        compare(c.value, 0, "Home = from")
        compare(moved.count, 8, "each effective key move emits moved(), PageUp at the end does not")
        // No step: a page is a tenth of the range.
        c.stepSize = 0
        c.value = 0.5 * c.to
        keyClick(Qt.Key_PageUp)
        compare(c.value, 60, "page without a step")
        c.enabled = false
        keyClick(Qt.Key_Home)
        compare(c.value, 60, "disabled ignores keys")
    }

    function test_31_slider_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const state of ["normal", "hover", "pressed", "disabled"])
                rows.push({ tag: state + "-" + scheme, scheme, state })
        return rows
    }
    function test_31_slider(data) {
        setScheme(data.scheme)
        const c = createTemporaryObject(sliderComponent, stage)
        const h = c.handle
        if (data.state === "hover" || data.state === "pressed")
            mouseMove(c, h.x + h.width / 2, h.y + h.height / 2)
        if (data.state === "pressed")
            mousePress(c, h.x + h.width / 2, h.y + h.height / 2)
        if (data.state === "disabled")
            c.enabled = false
        wait(0)
        const image = grabImage(stage)
        const y = c.y + h.y + h.height / 2
        const handleColor = image.pixel(c.x + h.x + h.width / 2, y)
        const filled = image.pixel(c.x + c.leftPadding + h.width, y)
        const rest = image.pixel(c.x + c.width - c.rightPadding - h.width, y)
        if (data.state === "pressed")
            mouseRelease(c, h.x + h.width / 2, h.y + h.height / 2)
        mouseMove(stage, 1, 1)
        if (data.state === "disabled") {
            verifyColor(handleColor, tok("text.disabled"), "handle")
            verifyColor(filled, tok("text.disabled"), "filled part")
            verifyColor(rest, tok("border.subtle"), "track")
            return
        }
        const expected = data.state === "pressed" ? "accent.pressed" : data.state === "hover" ? "accent.hover" : "accent.primary"
        verifyColor(handleColor, tok(expected), "handle")
        verifyColor(filled, tok("accent.primary"), "filled part")
        verifyColor(rest, tok("border.control"), "track (functional boundary)")
        const ratio = contrast(rest, tok("surface.base"))
        report("Slider", "track", rest, tok("surface.base"), ratio, 3)
        verify(ratio >= 3)
    }

    function test_32_sliderVerticalAndMirror() {
        const c = createTemporaryObject(sliderComponent, stage, { orientation: Qt.Vertical, height: 200, width: 40 })
        c.value = 100
        verify(c.handle.y < c.topPadding + 1, "vertical: the maximum is at the top")
        c.value = 0
        verify(c.handle.y > c.height / 2, "vertical: the minimum is at the bottom")
        const h = createTemporaryObject(sliderComponent, stage, { y: 300, value: 0 })
        h.LayoutMirroring.enabled = true
        wait(0)
        verify(h.handle.x > h.width / 2, "RTL: the minimum is on the right")
        keyClick(Qt.Key_Home)
    }

    // --- ComboBox -------------------------------------------------------------------------------

    function test_40_comboKeyboard() {
        const c = createTemporaryObject(comboComponent, stage)
        const activated = createTemporaryObject(signalSpy, tc, { target: c, signalName: "activated" })
        c.forceActiveFocus(Qt.TabFocusReason)
        verify(c.visualFocus)
        keyClick(Qt.Key_Down)
        compare(c.currentIndex, 1, "↓ on the closed box selects the next item")
        keyClick(Qt.Key_Space)
        tryCompare(c.popup, "opened", true)
        verify(!c.popup.modal, "the list is not modal")
        keyClick(Qt.Key_Down)
        compare(c.highlightedIndex, 2, "↓ in the list moves the highlight")
        keyClick(Qt.Key_Escape)
        tryCompare(c.popup, "visible", false)
        compare(c.currentIndex, 1, "Escape closes without a change")
        keyClick(Qt.Key_Space)
        tryCompare(c.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(c.popup, "visible", false)
        compare(c.currentIndex, 3, "Enter accepts the highlighted item")
        verify(activated.count >= 2)
        verify(c.activeFocus, "the focus returns to the box")
    }

    function test_41_combo_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const state of ["normal", "hover", "pressed", "disabled"])
                rows.push({ tag: state + "-" + scheme, scheme, state })
        return rows
    }
    function test_41_combo(data) {
        setScheme(data.scheme)
        const c = createTemporaryObject(comboComponent, stage)
        applyState(c, data.state)
        const image = grabImage(stage)
        const fill = image.pixel(c.x + c.width / 2, c.y + 3)
        const edge = image.pixel(c.x, c.y + c.height / 2)
        const chevron = strongestPixel(image, Qt.rect(c.x + c.indicator.x, c.y + c.indicator.y,
                                                      c.indicator.width, c.indicator.height), fill)
        releaseState(c, data.state)
        // The closed box has the colours of a standard button (CONTROLS-P0.md §4.1).
        const table = { normal: ["surface.base", "border.control", "text.secondary"],
                        hover: ["state.hover", "border.control", "text.secondary"],
                        pressed: ["state.pressed", "border.control", "text.secondary"],
                        disabled: ["state.disabled", "border.subtle", "text.disabled"] }
        const [fillTok, borderTok, chevronTok] = table[data.state]
        verifyColor(fill, tok(fillTok), "box fill")
        verifyColor(edge, tok(borderTok), "box edge")
        verifyColor(chevron, tok(chevronTok), "chevron", 32)
    }

    function test_42_comboList_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_42_comboList(data) {
        setScheme(data.scheme)
        const c = createTemporaryObject(comboComponent, stage, { currentIndex: 1 })
        c.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        tryCompare(c.popup, "opened", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Down)
        compare(c.highlightedIndex, 3)
        wait(0)
        const list = c.popup.contentItem
        const image = grabImage(tc)
        const current = list.itemAtIndex(1)
        const hot = list.itemAtIndex(3)
        const plain = list.itemAtIndex(2)
        const p = current.mapToItem(tc, current.width / 2, 2)
        verifyColor(image.pixel(p.x, p.y), tok("state.selected"), "current item: state.selected")
        const bar = current.mapToItem(tc, Theme.foundation.space.xs + 1, current.height / 2)
        verifyColor(image.pixel(bar.x, bar.y), tok("state.indicator"), "current item: selection bar (R-08)")
        const q = hot.mapToItem(tc, hot.width / 2, 2)
        verifyColor(image.pixel(q.x, q.y), tok("state.hover"), "highlighted item: hover layer")
        const r = plain.mapToItem(tc, plain.width / 2, 2)
        verifyColor(image.pixel(r.x, r.y), tok("surface.overlay"), "other items on surface.overlay")
        // The list surface and its border; no dimming over the page.
        const bg = c.popup.background
        const e = bg.mapToItem(tc, 0, bg.height / 2)
        verifyColor(image.pixel(e.x, e.y), tok("border.default"), "list border")
        verifyColor(image.pixel(tc.width - 2, tc.height - 2), tok("surface.base"), "page not dimmed")
        c.popup.close()
    }

    function test_43_comboEditable() {
        const c = createTemporaryObject(comboComponent, stage, { editable: true })
        const image = grabImage(stage)
        verifyColor(image.pixel(c.x + c.width / 2, c.y + 3), tok("surface.inset"), "editable: field fill")
        verifyColor(image.pixel(c.x, c.y + c.height / 2), tok("border.control"), "editable: field boundary")
        c.forceActiveFocus(Qt.TabFocusReason)
        c.editText = ""
        keyClick(Qt.Key_D)
        keyClick(Qt.Key_R)
        keyClick(Qt.Key_Return)
        compare(c.currentIndex, 1, "typed text selects the matching item")
        const focused = grabImage(stage)
        verifyColor(focused.pixel(c.x, c.y + c.height / 2), tok("border.focus"), "editing: border.focus")
    }

    // --- functional boundaries of the new controls on six surfaces (R-04) -----------------------

    function test_50_boundary_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const kind of ["CheckBox", "Switch", "Slider", "ComboBox"])
                for (const surface of tc.boundarySurfaces)
                    rows.push({ tag: [kind, surface, scheme].join("-"), scheme, kind, surface })
        return rows
    }
    function test_50_boundary(data) {
        setScheme(data.scheme)
        stage.color = tok(data.surface)
        const comp = { CheckBox: checkBoxComponent, Switch: switchComponent,
                       Slider: sliderComponent, ComboBox: comboComponent }[data.kind]
        const c = createTemporaryObject(comp, stage)
        wait(0)
        const image = grabImage(stage)
        let boundary, outside
        if (data.kind === "Slider") {
            const y = c.y + c.handle.y + c.handle.height / 2
            boundary = image.pixel(c.x + c.width - c.rightPadding - c.handle.width, y)
            outside = image.pixel(c.x + c.width - c.rightPadding - c.handle.width, c.y + 2)
        } else if (data.kind === "Switch") {
            // The straight top edge of the track (the round ends are antialiased).
            const o = at(c.indicator, 0, 0)
            boundary = image.pixel(o.x + c.indicator.width / 2, o.y)
            outside = image.pixel(o.x + c.indicator.width / 2, o.y - 1)
        } else {
            const item = data.kind === "ComboBox" ? c : c.indicator
            const o = at(item, 0, 0)
            boundary = image.pixel(o.x, o.y + item.height / 2)
            outside = image.pixel(o.x - 1, o.y + item.height / 2)
        }
        verifyColor(outside, tok(data.surface), "surface next to the boundary")
        verifyColor(boundary, tok("border.control"), "functional boundary")
        const ratio = contrast(boundary, outside)
        report("Boundary/" + data.kind, "on " + data.surface, boundary, outside, ratio, 3)
        verify(ratio >= 3, "boundary contrast " + ratio.toFixed(2))
    }

    // --- text scale and theme switch ------------------------------------------------------------

    function test_60_textScale_data() {
        return [{ tag: "100", scale: 1.0 }, { tag: "150", scale: 1.5 }, { tag: "200", scale: 2.0 }]
    }
    function test_60_textScale(data) {
        Theme.textScale = data.scale
        const controls = [createTemporaryObject(checkBoxComponent, stage),
                          createTemporaryObject(switchComponent, stage, { y: 120 }),
                          createTemporaryObject(comboComponent, stage, { y: 200 })]
        const line = Math.round(Theme.foundation.typeLineHeight.body * data.scale)
        for (const c of controls) {
            compare(c.font.pixelSize, Math.round(Theme.foundation.type.body * data.scale), String(c) + " font")
            verify(c.height >= Math.max(Theme.foundation.size.standard, line), String(c) + " height " + c.height)
        }
        // A long label wraps instead of being clipped.
        const box = createTemporaryObject(checkBoxComponent, stage, { y: 300, width: 160,
            text: "Bardzo długa etykieta pola wyboru, która musi się zawinąć w wielu wierszach" })
        verify(box.contentItem.lineCount > 1, "label wraps")
        verify(box.height >= box.contentItem.implicitHeight, "nothing clipped")
    }

    function test_61_themeSwitchLive() {
        const controls = [createTemporaryObject(checkBoxComponent, stage, { checked: true }),
                          createTemporaryObject(switchComponent, stage, { y: 100, checked: true }),
                          createTemporaryObject(sliderComponent, stage, { y: 160 }),
                          createTemporaryObject(comboComponent, stage, { y: 220 })]
        for (let i = 0; i < 4; ++i)
            Theme.mode = i % 2 === 0 ? Theme.Mode.Dark : Theme.Mode.Light
        const image = grabImage(stage)
        verifyColor(image.pixel(controls[0].indicator.x + controls[0].x + 10, controls[0].y + controls[0].indicator.y + 3),
                    tok("accent.primary"), "checked box after switching")
    }

    // --- fallback style (D06, D12) -------------------------------------------------------------

    Component { id: radioComponent; RadioButton { x: 40; y: 40; text: "Opcja" } }
    Component { id: spinComponent; SpinBox { x: 40; y: 100 } }
    Component { id: textAreaComponent; TextArea { x: 40; y: 160; text: "Obszar tekstu" } }
    Component {
        id: tabBarComponent
        TabBar {
            x: 40; y: 240
            TabButton { text: "Pierwsza" }
            TabButton { text: "Druga" }
        }
    }
    function test_70_fallback_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_70_fallback(data) {
        setScheme(data.scheme)
        Theme.textScale = 1.5
        // Qt delivers an application palette change to the items with the
        // next event loop iteration.
        wait(0)
        const radio = createTemporaryObject(radioComponent, stage)
        const spin = createTemporaryObject(spinComponent, stage)
        const area = createTemporaryObject(textAreaComponent, stage)
        const tabs = createTemporaryObject(tabBarComponent, stage)
        for (const c of [radio, spin, area, tabs]) {
            verify(c, "fallback control created")
            // Basic controls, not the TuxonUI style (not presented as styled).
            compare(c.font.family, Typography.body.font.family, String(c) + " font family from the Typography Runtime")
            compare(c.font.pixelSize, Typography.body.pixelSize, String(c) + " font size follows the text scale")
            verifyColor(c.palette.windowText, tok("text.primary"), String(c) + " windowText")
            verifyColor(c.palette.text, tok("text.primary"), String(c) + " text")
            verifyColor(c.palette.base, tok("surface.base"), String(c) + " base")
            verifyColor(c.palette.button, tok("surface.base"), String(c) + " button")
            verifyColor(c.palette.highlight, tok("accent.primary"), String(c) + " highlight")
            verifyColor(c.palette.mid, tok("border.control"), String(c) + " mid (borders)")
            verifyColor(c.palette.window, tok("background.primary"), String(c) + " window")
        }
        // Rendered: the text of a fallback control is drawn in text.primary.
        const image = grabImage(stage)
        const label = strongestPixel(image, Qt.rect(radio.x + radio.contentItem.x, radio.y + radio.contentItem.y,
                                                    radio.contentItem.width, radio.contentItem.height), tok("surface.base"))
        verifyColor(label, tok("text.primary"), "RadioButton label", 24)
        radio.enabled = false
        verifyColor(radio.palette.disabled.windowText, tok("text.disabled"), "disabled group")
        Theme.textScale = 1.0
    }
}

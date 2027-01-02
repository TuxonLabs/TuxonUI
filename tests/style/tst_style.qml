// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// Tests of the Tuxon.UI.Style controls (M55.3). The style is chosen in main.cpp
// before the engine starts; this file uses the standard QtQuick.Controls import.
//
// Expected colours come from the state → token tables of
// docs/design-language/components/CONTROLS-P0.md, written here independently of
// the style code. Colours and contrast are MEASURED on the rendered controls
// (software renderer, offscreen), not taken from the token pairs.
TestCase {
    id: tc
    name: "Style"
    width: 640
    height: 480
    visible: true
    when: windowShown

    // Controls sit on a base surface, as in applications.
    Rectangle {
        id: stage
        anchors.fill: parent
        color: Theme.colors.surface.base
    }

    // --- helpers ---------------------------------------------------------------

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

    // The pixel in a rectangle of the image with the highest contrast to bg:
    // the rendered text or icon colour (full-coverage glyph pixels).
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

    // Results are printed for the M55.3 report: "CONTRAST control theme state ratio".
    function report(control, state, fg, bg, ratio, threshold) {
        console.log("CONTRAST", control, Theme.resolvedScheme === Theme.Scheme.Dark ? "dark" : "light", state,
                    hex(fg), "on", hex(bg), ratio.toFixed(2), ratio >= threshold ? "PASS" : "FAIL", ">=" + threshold)
    }

    function setScheme(scheme) {
        Theme.mode = scheme === "dark" ? Theme.Mode.Dark : Theme.Mode.Light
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
        wait(0) // pending events; grabImage() renders synchronously
    }
    function releaseState(control, state) {
        if (state === "pressed")
            mouseRelease(control, control.width / 2, control.height / 2)
        mouseMove(stage, 1, 1)
    }

    function initTestCase() {
        // Colour transitions would make the sampled colour depend on timing.
        Theme.reducedMotion = true
    }
    function init() {
        // A binding error, "undefined" or a missing type fails the test.
        failOnWarning(/.*/)
        Theme.textScale = 1.0
        Theme.mode = Theme.Mode.Light
        mouseMove(stage, 1, 1)
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
        Theme.textScale = 1.0
    }

    Component { id: buttonComponent; Button { text: "Zażółć" } }
    Component { id: toolButtonComponent; ToolButton { icon.name: "edit-find-symbolic"; text: "Szukaj"; display: AbstractButton.IconOnly } }
    Component { id: textFieldComponent; TextField { width: 240 } }
    Component { id: delegateComponent; ItemDelegate { width: 300; text: "Element listy żółć" } }
    Component { id: labelComponent; Label { text: "Etykieta ąęż" } }
    Component {
        id: scrollComponent
        ScrollView {
            id: sv
            width: 200
            height: 120
            Label { width: sv.availableWidth; wrapMode: Text.Wrap; text: Array(40).fill("Długi tekst do przewijania.").join(" ") }
        }
    }
    Component {
        id: popupComponent
        Popup {
            x: 40
            y: 40
            focus: true
            Label { text: "Popup" }
        }
    }
    Component { id: fallbackComponent; RadioButton { text: "Kontrolka spoza stylu" } }

    // --- creation and style ------------------------------------------------------

    function test_01_creation_data() {
        return [
            { tag: "Label", component: labelComponent, type: "Label" },
            { tag: "Button", component: buttonComponent, type: "Button" },
            { tag: "ToolButton", component: toolButtonComponent, type: "ToolButton" },
            { tag: "TextField", component: textFieldComponent, type: "TextField" },
            { tag: "ScrollView", component: scrollComponent, type: "ScrollView" },
            { tag: "ItemDelegate", component: delegateComponent, type: "ItemDelegate" },
            { tag: "Popup", component: popupComponent, type: "Popup" }
        ]
    }
    function test_01_creation(data) {
        const control = createTemporaryObject(data.component, stage)
        verify(control, data.tag + " created")
        // The type comes from Tuxon.UI.Style: its QML file is the style's.
        verify(String(control).indexOf(data.type) === 0, String(control))
        if (data.tag === "Button" || data.tag === "ToolButton" || data.tag === "ItemDelegate")
            verify(control.background && control.contentItem)
        if (data.tag !== "Popup" && data.tag !== "Label" && data.tag !== "ScrollView")
            verify(control.implicitHeight >= Theme.foundation.size.standard, data.tag + " minimum height")
    }

    function test_02_basicFallback() {
        // RadioButton is not part of the style (P3): Basic is used, without
        // warnings. Its colours and font: tst_p1_controls.qml, test_70_fallback.
        const box = createTemporaryObject(fallbackComponent, stage)
        verify(box)
        verify(box.indicator, "Basic indicator")
        verify(box.implicitWidth > 0)
    }

    // --- Button: rendered colours per variant and state -------------------------

    readonly property var buttonTable: ({
        "standard": {
            normal: ["surface.base", "text.primary", "border.control"],
            hover: ["state.hover", "text.primary", "border.control"],
            pressed: ["state.pressed", "text.primary", "border.control"],
            disabled: ["state.disabled", "text.disabled", "border.subtle"],
            focus: ["surface.base", "text.primary", "border.control"],
            checked: ["accent.primary", "accent.foreground", ""]
        },
        "accent": {
            normal: ["accent.primary", "accent.foreground", ""],
            hover: ["accent.hover", "accent.foreground", ""],
            pressed: ["accent.pressed", "accent.foreground", ""],
            disabled: ["state.disabled", "text.disabled", ""],
            focus: ["accent.primary", "accent.foreground", ""]
        },
        "destructive": {
            normal: ["surface.base", "status.error.value", "border.control"],
            hover: ["status.error.surface", "status.error.value", "border.control"],
            pressed: ["status.error.surface", "status.error.value", "status.error.value"],
            disabled: ["state.disabled", "text.disabled", "border.subtle"],
            focus: ["surface.base", "status.error.value", "border.control"]
        },
        "flat": {
            normal: ["surface.base", "text.primary", ""],
            hover: ["state.hover", "text.primary", ""],
            pressed: ["state.pressed", "text.primary", ""],
            disabled: ["surface.base", "text.disabled", ""],
            focus: ["surface.base", "text.primary", ""]
        }
    })

    function test_10_buttonColors_data() {
        const rows = []
        for (const scheme of ["light", "dark"]) {
            for (const variant of ["standard", "accent", "destructive", "flat"]) {
                for (const state of Object.keys(tc.buttonTable[variant]))
                    rows.push({ tag: variant + "-" + state + "-" + scheme, scheme: scheme, variant: variant, state: state })
            }
        }
        return rows
    }
    function test_10_buttonColors(data) {
        setScheme(data.scheme)
        const props = { x: 40, y: 40 }
        if (data.variant === "accent")
            props.highlighted = true
        if (data.variant === "flat")
            props.flat = true
        if (data.state === "checked") {
            props.checkable = true
            props.checked = true
        }
        const button = createTemporaryObject(buttonComponent, stage, props)
        if (data.variant === "destructive")
            button.DialogButtonBox.buttonRole = DialogButtonBox.DestructiveRole
        applyState(button, data.state)

        const expected = tc.buttonTable[data.variant][data.state]
        const image = grabImage(button)
        // Background in the right padding, away from the label.
        const bg = image.pixel(button.width - button.rightPadding / 2, button.height / 2)
        verifyColor(bg, tok(expected[0]), "background")
        if (expected[2].length > 0)
            verifyColor(image.pixel(0, button.height / 2), tok(expected[2]), "border")
        else
            verifyColor(image.pixel(0, button.height / 2), bg, "no border")

        const content = button.contentItem
        const fg = strongestPixel(image, Qt.rect(content.x, content.y, content.width, content.height), bg)
        verifyColor(fg, tok(expected[1]), "label", 24)

        if (data.state !== "disabled") {
            const ratio = contrast(fg, bg)
            report("Button/" + data.variant, data.state, fg, bg, ratio, 4.5)
            // R-03 (Color System 1.3, D-26): the Dark accent pressed label
            // reaches 4.5:1 too; no exception remains.
            verify(ratio >= 4.5, "label contrast " + ratio.toFixed(2))
        }
        releaseState(button, data.state)
    }

    // --- functional control boundaries (R-04, Color System 1.3, D-26) -----------
    // A standard or destructive button and a text field are recognised only
    // by their border. In every active state the rendered border is
    // border.control (border.focus while a text field is edited) and keeps
    // at least 3:1 against each surface the control
    // may sit on (WCAG 2.2, 1.4.11). Sampled on one synchronous grab per row
    // (no waiting for a frame that may not come).
    readonly property var boundarySurfaces: ["background.primary", "background.secondary", "surface.base",
                                             "surface.raised", "surface.inset", "surface.overlay"]
    function test_12_controlBoundary_data() {
        const rows = []
        const controls = { standard: ["normal", "hover", "pressed", "focus"],
                           destructive: ["normal", "hover", "focus"],
                           field: ["normal", "hover", "focus"] }
        for (const scheme of ["light", "dark"])
            for (const kind of Object.keys(controls))
                for (const state of controls[kind])
                    for (const surface of tc.boundarySurfaces)
                        rows.push({ tag: [kind, state, surface, scheme].join("-"), scheme, kind, state, surface })
        return rows
    }
    function test_12_controlBoundary(data) {
        setScheme(data.scheme)
        stage.color = tok(data.surface)
        try {
            const c = createTemporaryObject(data.kind === "field" ? textFieldComponent : buttonComponent, stage, { x: 40, y: 40 })
            if (data.kind === "destructive")
                c.DialogButtonBox.buttonRole = DialogButtonBox.DestructiveRole
            if (data.state === "hover" || data.state === "pressed")
                mouseMove(c, c.width / 2, c.height / 2)
            if (data.state === "pressed")
                mousePress(c, c.width / 2, c.height / 2)
            if (data.state === "focus")
                c.forceActiveFocus(Qt.TabFocusReason)
            wait(0)
            const image = grabImage(stage)
            const border = image.pixel(c.x, c.y + c.height / 2)
            const outside = image.pixel(c.x - 1, c.y + c.height / 2)  // focus gap shows the surface (R-05)
            if (data.state === "pressed")
                mouseRelease(c, c.width / 2, c.height / 2)
            mouseMove(stage, 1, 1)
            verifyColor(outside, tok(data.surface), "surface next to the control")
            // A focused text field is editing: its boundary is border.focus
            // (CONTROLS-P0.md §6), which must also keep 3:1.
            const expected = data.kind === "field" && data.state === "focus" ? "border.focus" : "border.control"
            verifyColor(border, tok(expected), "functional boundary")
            const ratio = contrast(border, outside)
            report("Boundary/" + data.kind, data.state + " on " + data.surface, border, outside, ratio, 3)
            verify(ratio >= 3, "boundary contrast " + ratio.toFixed(2))
        } finally {
            stage.color = Qt.binding(() => Theme.colors.surface.base)
        }
    }

    // --- text on state surfaces (R-10, Color System 1.3, D-26) -----------------
    // Rule: plain text on state.hover and state.pressed is text.primary;
    // text.secondary only where a test confirms 4.5:1 on the real surface.
    // Token level: the default role keeps AA on both state surfaces.
    // Rendered: every P0 control with a state fill draws its label in
    // text.primary with at least 4.5:1 against that fill.
    function test_13_textOnStateSurfaces_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const kind of ["Button", "Button flat", "ToolButton", "ItemDelegate"])
                for (const state of ["hover", "pressed"])
                    rows.push({ tag: [kind, state, scheme].join("-"), scheme, kind, state })
        return rows
    }
    function test_13_textOnStateSurfaces(data) {
        setScheme(data.scheme)
        const surface = tok("state." + data.state)
        verify(contrast(tok("text.primary"), surface) >= 4.5, "text.primary on state." + data.state)
        const comp = data.kind === "ItemDelegate" ? delegateComponent
                   : data.kind === "ToolButton" ? toolButtonComponent : buttonComponent
        const props = { x: 40, y: 40 }
        if (data.kind === "Button flat")
            props.flat = true
        if (data.kind === "ToolButton")
            props.display = AbstractButton.TextOnly
        const c = createTemporaryObject(comp, stage, props)
        mouseMove(c, c.width / 2, c.height / 2)
        if (data.state === "pressed")
            mousePress(c, c.width / 2, c.height / 2)
        wait(0)
        const image = grabImage(c)
        const bg = image.pixel(c.width - 6, c.height / 2)
        const content = c.contentItem
        const fg = strongestPixel(image, Qt.rect(content.x, content.y, content.width, content.height), bg)
        if (data.state === "pressed")
            mouseRelease(c, c.width / 2, c.height / 2)
        mouseMove(stage, 1, 1)
        verifyColor(bg, surface, "state fill")
        verifyColor(fg, tok("text.primary"), "label role", 24)
        const ratio = contrast(fg, bg)
        report("R-10/" + data.kind, data.state, fg, bg, ratio, 4.5)
        verify(ratio >= 4.5, "label contrast " + ratio.toFixed(2))
    }

    // --- focus ring ---------------------------------------------------------------

    function test_11_focusRing_data() {
        return [
            { tag: "standard-light", scheme: "light", accent: false },
            { tag: "accent-light", scheme: "light", accent: true },
            { tag: "standard-dark", scheme: "dark", accent: false },
            { tag: "accent-dark", scheme: "dark", accent: true }
        ]
    }
    function test_11_focusRing(data) {
        setScheme(data.scheme)
        const button = createTemporaryObject(buttonComponent, stage, { x: 40, y: 40, highlighted: data.accent })
        const image = grabImage(stage)
        const before = image.pixel(button.x - 3, button.y + button.height / 2)
        button.forceActiveFocus(Qt.TabFocusReason)
        verify(button.visualFocus)
        wait(0) // pending events; grabImage() renders synchronously
        const focused = grabImage(stage)
        const gap = Theme.foundation.focus.gap
        const width = Theme.foundation.focus.width
        // Ring: focus.width pixels at a distance of focus.gap from the edge.
        const ring = focused.pixel(button.x - gap - width / 2, button.y + button.height / 2)
        const inGap = focused.pixel(button.x - gap / 2, button.y + button.height / 2)
        verifyColor(ring, tok("state.focus"), "ring")
        verifyColor(inGap, tok("surface.base"), "gap shows the surface (R-05)")
        verifyColor(before, tok("surface.base"), "no ring before focus")
        const ratio = contrast(ring, inGap)
        report("FocusIndicator/" + (data.accent ? "accent" : "standard"), "focus", ring, inGap, ratio, 3)
        verify(ratio >= 3, "ring contrast " + ratio.toFixed(2))
        // A mouse click gives focus without the ring.
        button.focus = false
        mouseClick(button)
        verify(!button.visualFocus)
    }

    // --- keyboard and signals --------------------------------------------------------

    function test_20_buttonKeyboard() {
        const button = createTemporaryObject(buttonComponent, stage, { x: 40, y: 40 })
        const spy = createTemporaryObject(signalSpy, tc, { target: button, signalName: "clicked" })
        button.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        compare(spy.count, 1, "Space")
        keyClick(Qt.Key_Return)
        compare(spy.count, 2, "Enter")
        keyClick(Qt.Key_Enter)
        compare(spy.count, 3, "keypad Enter")
        mouseClick(button)
        compare(spy.count, 4, "mouse")
        button.enabled = false
        mouseClick(button)
        compare(spy.count, 4, "disabled ignores clicks")
    }

    function test_21_checkableAndTab() {
        const first = createTemporaryObject(buttonComponent, stage, { x: 20, y: 20, text: "Pierwszy" })
        const second = createTemporaryObject(buttonComponent, stage, { x: 200, y: 20, text: "Drugi", checkable: true })
        first.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Tab)
        verify(second.activeFocus && second.visualFocus, "Tab moves the focus")
        keyClick(Qt.Key_Space)
        verify(second.checked, "Space toggles")
        keyClick(Qt.Key_Backtab)
        verify(first.activeFocus, "Shift+Tab moves back")
    }

    Component { id: signalSpy; SignalSpy {} }

    function test_22_textFieldKeyboard() {
        const field = createTemporaryObject(textFieldComponent, stage, { x: 20, y: 20 })
        const spy = createTemporaryObject(signalSpy, tc, { target: field, signalName: "accepted" })
        field.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_A)
        keyClick(Qt.Key_B)
        compare(field.text, "ab")
        keyClick(Qt.Key_Return)
        compare(spy.count, 1)
        keySequence(StandardKey.SelectAll)
        compare(field.selectedText, "ab")
    }

    function test_23_delegateKeyboard() {
        const item = createTemporaryObject(delegateComponent, stage, { x: 20, y: 20 })
        const spy = createTemporaryObject(signalSpy, tc, { target: item, signalName: "clicked" })
        item.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        compare(spy.count, 1)
    }

    function test_24_popupEscape() {
        const popup = createTemporaryObject(popupComponent, stage)
        popup.open()
        tryCompare(popup, "opened", true)
        keyClick(Qt.Key_Escape)
        tryCompare(popup, "visible", false)
    }

    // --- accessibility -----------------------------------------------------------------

    // Roles and names as seen by assistive technology: tst_style_accessible (C++).
    function test_30_decorationsIgnored() {
        const button = createTemporaryObject(buttonComponent, stage)
        compare(button.background.children[1].Accessible.ignored, true, "focus ring hidden from assistive technology")
    }

    function test_31_toolTipOnIconOnlyToolButton() {
        const tool = createTemporaryObject(toolButtonComponent, stage, { x: 100, y: 100 })
        compare(tool.ToolTip.delay, Application.styleHints.mousePressAndHoldInterval, "delay")
        mouseMove(tool, tool.width / 2, tool.height / 2)
        tryVerify(() => tool.ToolTip.toolTip.visible, 5000, "tool tip shown after the delay")
        const tip = tool.ToolTip.toolTip
        compare(tip.text, "Szukaj")
        compare(tip.font.pixelSize, Typography.caption.pixelSize)
        compare(tip.background.color, tok("surface.overlay"))
        mouseMove(stage, 1, 1)
        tryVerify(() => !tool.ToolTip.toolTip.visible, 5000)
    }

    // --- TextField ------------------------------------------------------------------------

    function test_40_textField_data() {
        const rows = []
        for (const scheme of ["light", "dark"]) {
            rows.push({ tag: "normal-" + scheme, scheme: scheme, state: "normal", bg: "surface.inset", border: "border.control", fg: "text.primary", width: 1 })
            rows.push({ tag: "hover-" + scheme, scheme: scheme, state: "hover", bg: "surface.inset", border: "border.control", fg: "text.primary", width: 2 })
            rows.push({ tag: "editing-" + scheme, scheme: scheme, state: "editing", bg: "surface.base", border: "border.focus", fg: "text.primary", width: 2 })
            rows.push({ tag: "readonly-" + scheme, scheme: scheme, state: "readonly", bg: "surface.base", border: "border.subtle", fg: "text.primary", width: 1 })
            rows.push({ tag: "invalid-" + scheme, scheme: scheme, state: "invalid", bg: "surface.inset", border: "status.error.value", fg: "text.primary", width: 2 })
            rows.push({ tag: "disabled-" + scheme, scheme: scheme, state: "disabled", bg: "state.disabled", border: "border.subtle", fg: "text.disabled", width: 1 })
            rows.push({ tag: "placeholder-" + scheme, scheme: scheme, state: "placeholder", bg: "surface.inset", border: "border.control", fg: "text.secondary", width: 1 })
        }
        return rows
    }
    Component { id: intValidator; IntValidator { bottom: 1; top: 100 } }
    function test_40_textField(data) {
        setScheme(data.scheme)
        const props = { x: 40, y: 40, text: "Tekst żółć 12" }
        if (data.state === "placeholder") {
            props.text = ""
            props.placeholderText = "Podpowiedź żółć"
        }
        if (data.state === "readonly")
            props.readOnly = true
        const field = createTemporaryObject(textFieldComponent, stage, props)
        if (data.state === "invalid") {
            field.validator = createTemporaryObject(intValidator, field)
            field.text = "250"
            verify(!field.acceptableInput)
        }
        if (data.state === "editing")
            field.forceActiveFocus(Qt.MouseFocusReason)
        applyState(field, data.state === "editing" ? "" : data.state)
        wait(0) // pending events; grabImage() renders synchronously
        const image = grabImage(field)
        const bg = image.pixel(field.width - field.rightPadding / 2, field.height / 2)
        verifyColor(bg, tok(data.bg), "background")
        verifyColor(image.pixel(0, field.height / 2), tok(data.border), "border")
        verifyColor(image.pixel(data.width - 1, field.height / 2), tok(data.border), "border width " + data.width)
        const fg = strongestPixel(image, Qt.rect(field.leftPadding, field.topPadding, field.width / 2, field.height - field.topPadding - field.bottomPadding), bg)
        verifyColor(fg, tok(data.fg), "text", 24)
        if (data.state !== "disabled") {
            const ratio = contrast(fg, bg)
            report("TextField", data.state, fg, bg, ratio, 4.5)
            verify(ratio >= 4.5, "text contrast " + ratio.toFixed(2))
        }
        releaseState(field, data.state)
    }

    function test_41_textFieldKeyboardFocusRing() {
        const field = createTemporaryObject(textFieldComponent, stage, { x: 40, y: 40 })
        field.forceActiveFocus(Qt.TabFocusReason)
        wait(0) // pending events; grabImage() renders synchronously
        const image = grabImage(stage)
        const ring = image.pixel(field.x - Theme.foundation.focus.gap - 1, field.y + field.height / 2)
        verifyColor(ring, tok("state.focus"), "keyboard focus ring")
        field.focus = false
        mouseClick(field)
        verify(field.activeFocus)
        wait(0) // pending events; grabImage() renders synchronously
        verifyColor(grabImage(stage).pixel(field.x - Theme.foundation.focus.gap - 1, field.y + field.height / 2),
                    tok("surface.base"), "no ring after a mouse click")
    }

    function test_42_selection() {
        const field = createTemporaryObject(textFieldComponent, stage, { x: 40, y: 40, text: "WWWWWWWW" })
        field.forceActiveFocus(Qt.MouseFocusReason)
        field.selectAll()
        wait(0) // pending events; grabImage() renders synchronously
        const image = grabImage(field)
        const bg = image.pixel(field.leftPadding + 1, field.topPadding + 2)
        verifyColor(bg, tok("state.selection.background"), "selection background")
        const fg = strongestPixel(image, Qt.rect(field.leftPadding, field.topPadding, field.contentWidth, field.contentHeight), bg)
        verifyColor(fg, tok("state.selection.foreground"), "selected text", 24)
        const ratio = contrast(fg, bg)
        report("TextField", "selection", fg, bg, ratio, 4.5)
        verify(ratio >= 4.5)
    }

    // --- ToolButton -------------------------------------------------------------------------

    function test_50_toolButton_data() {
        const rows = []
        for (const scheme of ["light", "dark"]) {
            rows.push({ tag: "normal-" + scheme, scheme: scheme, state: "normal", bg: "surface.base", fg: "text.primary" })
            rows.push({ tag: "hover-" + scheme, scheme: scheme, state: "hover", bg: "state.hover", fg: "text.primary" })
            rows.push({ tag: "pressed-" + scheme, scheme: scheme, state: "pressed", bg: "state.pressed", fg: "text.primary" })
            rows.push({ tag: "checked-" + scheme, scheme: scheme, state: "checked", bg: "accent.primary", fg: "accent.foreground" })
            rows.push({ tag: "disabled-" + scheme, scheme: scheme, state: "disabled", bg: "surface.base", fg: "text.disabled" })
        }
        return rows
    }
    function test_50_toolButton(data) {
        setScheme(data.scheme)
        const props = { x: 40, y: 40 }
        if (data.state === "checked") {
            props.checkable = true
            props.checked = true
        }
        const tool = createTemporaryObject(toolButtonComponent, stage, props)
        compare(tool.width, tool.height, "icon-only is square")
        applyState(tool, data.state)
        const image = grabImage(tool)
        const bg = image.pixel(2, tool.height / 2)
        verifyColor(bg, tok(data.bg), "background")
        const fg = strongestPixel(image, Qt.rect(tool.leftPadding, tool.topPadding, tool.availableWidth, tool.availableHeight), bg)
        verifyColor(fg, tok(data.fg), "icon", 24)
        if (data.state !== "disabled") {
            const ratio = contrast(fg, bg)
            report("ToolButton(icon)", data.state, fg, bg, ratio, 3)
            verify(ratio >= 3, "icon contrast " + ratio.toFixed(2))
        }
        releaseState(tool, data.state)
    }

    // --- ItemDelegate -------------------------------------------------------------------------

    function test_60_delegate_data() {
        const rows = []
        for (const scheme of ["light", "dark"]) {
            rows.push({ tag: "normal-" + scheme, scheme: scheme, state: "normal", bg: "surface.base", fg: "text.primary", mark: "" })
            rows.push({ tag: "hover-" + scheme, scheme: scheme, state: "hover", bg: "state.hover", fg: "text.primary", mark: "" })
            rows.push({ tag: "pressed-" + scheme, scheme: scheme, state: "pressed", bg: "state.pressed", fg: "text.primary", mark: "" })
            rows.push({ tag: "selected-" + scheme, scheme: scheme, state: "selected", bg: "state.selected", fg: "text.primary", mark: "state.indicator" })
            rows.push({ tag: "selected-hover-" + scheme, scheme: scheme, state: "selected-hover", bg: "state.hover", fg: "text.primary", mark: "state.indicator" })
            rows.push({ tag: "selected-pressed-" + scheme, scheme: scheme, state: "selected-pressed", bg: "state.pressed", fg: "text.primary", mark: "state.indicator" })
            rows.push({ tag: "disabled-" + scheme, scheme: scheme, state: "disabled", bg: "surface.base", fg: "text.disabled", mark: "" })
        }
        return rows
    }
    function test_60_delegate(data) {
        setScheme(data.scheme)
        const item = createTemporaryObject(delegateComponent, stage, { x: 20, y: 40, highlighted: data.state.startsWith("selected") })
        const action = data.state === "selected-hover" ? "hover" : data.state === "selected-pressed" ? "pressed" : data.state
        applyState(item, action)
        const image = grabImage(item)
        const bg = image.pixel(item.width - item.rightPadding / 2, item.height / 2)
        verifyColor(bg, tok(data.bg), "row background")
        const content = item.contentItem
        const fg = strongestPixel(image, Qt.rect(content.x, content.y, content.width, content.height), bg)
        verifyColor(fg, tok(data.fg), "text", 24)
        if (data.mark.length > 0) {
            const mark = image.pixel(Theme.foundation.space.xs + Theme.foundation.space.xs / 2, item.height / 2)
            verifyColor(mark, tok(data.mark), "selection mark (R-08)")
            const markRatio = contrast(mark, bg)
            report("ItemDelegate/mark", data.state, mark, bg, markRatio, 3)
            verify(markRatio >= 3, "selection mark contrast " + markRatio.toFixed(2))
        }
        if (data.state !== "disabled") {
            const ratio = contrast(fg, bg)
            report("ItemDelegate", data.state, fg, bg, ratio, 4.5)
            verify(ratio >= 4.5, "text contrast " + ratio.toFixed(2))
        }
        releaseState(item, action)
    }

    function test_61_delegateFocusRingInside() {
        const item = createTemporaryObject(delegateComponent, stage, { x: 20, y: 40 })
        item.forceActiveFocus(Qt.TabFocusReason)
        wait(0) // pending events; grabImage() renders synchronously
        const image = grabImage(item)
        // The ring's outer edge is the row edge: top pixel rows of the row.
        verifyColor(image.pixel(item.width / 2, 0), tok("state.indicator"), "ring at the row edge")
        verifyColor(image.pixel(item.width / 2, Theme.foundation.focus.width + Theme.foundation.focus.gap / 2), tok("surface.base"), "gap")
        // Nothing outside the row.
        verifyColor(grabImage(stage).pixel(item.x + item.width / 2, item.y - 1), tok("surface.base"), "no ring outside")
    }

    // --- ScrollBar ------------------------------------------------------------------------------

    function test_70_scrollBar() {
        for (const scheme of ["light", "dark"]) {
            setScheme(scheme)
            const view = createTemporaryObject(scrollComponent, stage, { x: 40, y: 40 })
            const bar = view.ScrollBar.vertical
            verify(bar.size < 1.0)
            verify(bar.visible, "visible while the content does not fit, without interaction")
            wait(0) // pending events; grabImage() renders synchronously
            let image = grabImage(view)
            const cx = bar.x + bar.width / 2
            const handle = image.pixel(cx, bar.y + bar.height * bar.position + 4)
            verifyColor(handle, tok("text.tertiary"), "handle " + scheme)
            const ratio = contrast(handle, tok("surface.base"))
            report("ScrollBar/handle", "normal", handle, tok("surface.base"), ratio, 3)
            verify(ratio >= 3)
            compare(bar.contentItem.children[0].width, Theme.foundation.space.xs, "thin at rest")
            mouseMove(bar, bar.width / 2, bar.height / 2)
            tryCompare(bar.contentItem.children[0], "width", Theme.foundation.space.sm)
            wait(0) // pending events; grabImage() renders synchronously
            image = grabImage(view)
            verifyColor(image.pixel(cx, bar.y + bar.height * bar.position + 4), tok("text.secondary"), "handle hover " + scheme)
            mouseMove(stage, 1, 1)
        }
    }

    function test_71_scrollViewKeyboardAndFit() {
        const view = createTemporaryObject(scrollComponent, stage, { x: 40, y: 40 })
        const bar = view.ScrollBar.vertical
        const before = bar.position
        bar.increase()
        verify(bar.position > before, "the bar follows scrolling")
        verify(bar.visible)
        // Content that fits: no bar.
        view.height = 2000
        tryVerify(() => !view.ScrollBar.vertical.visible)
    }

    // --- Label ------------------------------------------------------------------------------------

    function test_80_label() {
        const label = createTemporaryObject(labelComponent, stage)
        compare(label.color, tok("text.primary"))
        compare(label.font.pixelSize, Typography.body.pixelSize)
        compare(label.lineHeight, Typography.body.lineHeight)
        compare(label.lineHeightMode, Text.FixedHeight)
        label.font = Typography.heading.font
        compare(label.lineHeight, Typography.heading.lineHeight, "line height follows the role")
        label.enabled = false
        compare(label.color, tok("text.disabled"))
        compare(label.linkColor, tok("accent.text"))
    }

    // --- Popup -------------------------------------------------------------------------------------

    function test_90_popup() {
        for (const scheme of ["light", "dark"]) {
            setScheme(scheme)
            const popup = createTemporaryObject(popupComponent, stage, { modal: true })
            popup.open()
            tryCompare(popup, "opened", true)
            compare(popup.background.color, tok("surface.overlay"))
            compare(popup.background.border.color, tok("border.default"))
            compare(popup.background.radius, Theme.foundation.radius.card)
            compare(popup.padding, Theme.foundation.space.md)
            // A modal popup dims the content with surface.scrim (Color System
            // 1.4, D-27; until 1.3 it did not dim, TBD-C04). The overlay is
            // outside the stage: grab the window.
            wait(0) // pending events; grabImage() renders synchronously
            const scrim = tok("surface.scrim"), base = tok("surface.base")
            const dimmed = Qt.rgba(scrim.a * scrim.r + (1 - scrim.a) * base.r,
                                   scrim.a * scrim.g + (1 - scrim.a) * base.g,
                                   scrim.a * scrim.b + (1 - scrim.a) * base.b, 1)
            verifyColor(grabImage(tc).pixel(tc.width - 4, tc.height - 4), dimmed, "surface.scrim " + scheme)
            popup.close()
            tryCompare(popup, "visible", false)
        }
    }

    // --- theme switch without restart ----------------------------------------------------------------

    function test_95_themeSwitchLive() {
        const button = createTemporaryObject(buttonComponent, stage, { x: 40, y: 40 })
        const field = createTemporaryObject(textFieldComponent, stage, { x: 40, y: 100, text: "abc" })
        for (let i = 0; i < 4; ++i) {
            const scheme = i % 2 === 0 ? "dark" : "light"
            setScheme(scheme)
            wait(0) // pending events; grabImage() renders synchronously
            verifyColor(grabImage(button).pixel(button.width - button.rightPadding / 2, button.height / 2), tok("surface.base"), "button " + scheme)
            verifyColor(grabImage(field).pixel(field.width - 4, field.height / 2), tok("surface.inset"), "field " + scheme)
        }
    }

    // --- scaling ---------------------------------------------------------------------------------------

    function test_96_textScale_data() {
        return [
            { tag: "100", scale: 1.0 }, { tag: "125", scale: 1.25 },
            { tag: "150", scale: 1.5 }, { tag: "200", scale: 2.0 }
        ]
    }
    function test_96_textScale(data) {
        Theme.textScale = data.scale
        const controls = [
            createTemporaryObject(buttonComponent, stage),
            createTemporaryObject(toolButtonComponent, stage, { display: AbstractButton.TextBesideIcon }),
            createTemporaryObject(textFieldComponent, stage, { text: "Żółć ąę" }),
            createTemporaryObject(delegateComponent, stage)
        ]
        for (const c of controls) {
            verify(c.height >= Theme.foundation.size.standard, String(c) + " minimum height")
            const line = Math.round(Theme.foundation.typeLineHeight.body * data.scale)
            // The content fits: controls grow with the text, nothing is clipped.
            const content = c.contentItem ? c.contentItem.implicitHeight : c.contentHeight
            verify(c.height >= c.topPadding + c.bottomPadding + Math.min(line, content),
                   String(c) + " height " + c.height + " for line " + line)
            if (data.scale >= 1.5)
                verify(c.height > Theme.foundation.size.standard, String(c) + " grows")
            compare(c.font.pixelSize, Math.round(Theme.foundation.type.body * data.scale))
        }
    }

    // --- theme switch timing (reported, no threshold) ------------------------------------------------

    Component {
        id: manyControls
        Grid {
            columns: 10
            Repeater {
                model: 50
                Button { text: "Przycisk" }
            }
            Repeater {
                model: 50
                TextField { text: "Pole"; width: 120 }
            }
            Repeater {
                model: 50
                ItemDelegate { text: "Wiersz"; width: 120 }
            }
            Repeater {
                model: 50
                Label { text: "Etykieta" }
            }
        }
    }
    function test_99_themeSwitchTiming() {
        const grid = createTemporaryObject(manyControls, stage)
        grabImage(grid) // rendered once before the timing (synchronous)
        const times = []
        for (let i = 0; i < 40; ++i) {
            const t0 = Date.now()
            Theme.mode = i % 2 === 0 ? Theme.Mode.Dark : Theme.Mode.Light
            const t1 = Date.now()
            times.push(t1 - t0)
        }
        times.sort((a, b) => a - b)
        console.log("THEME_SWITCH controls=200 switches=40 median_ms=" + times[20] + " max_ms=" + times[39])
        verify(grid.children.length > 0)
    }
}

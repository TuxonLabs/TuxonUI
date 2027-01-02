// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// Tests of the P1 overlays of Tuxon.UI.Style (M55.4): Dialog,
// DialogButtonBox, Menu, MenuItem, MenuSeparator and the modal dimming
// surface.scrim of Popup (Color System 1.4, D-27). Expected colours come from
// docs/design-language/components/COMPONENTS-P1.md and are MEASURED on the
// rendered window (software renderer, offscreen).
TestCase {
    id: tc
    name: "P1Overlays"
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

    // Colour of a translucent token composed over an opaque colour (source-over).
    function over(top, bottom) {
        return Qt.rgba(top.a * top.r + (1 - top.a) * bottom.r,
                       top.a * top.g + (1 - top.a) * bottom.g,
                       top.a * top.b + (1 - top.a) * bottom.b, 1)
    }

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
    Component {
        id: dialogComponent
        Dialog {
            x: 200; y: 150; width: 400
            modal: true
            title: "Usunąć plik „żółw.txt”?"
            standardButtons: Dialog.Ok | Dialog.Cancel
            Label { text: "Tej operacji nie można cofnąć."; width: parent.width; wrapMode: Text.Wrap }
        }
    }
    Component {
        id: fieldDialogComponent
        Dialog {
            x: 200; y: 150; width: 400
            modal: true
            title: "Nazwa"
            standardButtons: Dialog.Ok | Dialog.Cancel
            TextField { focus: true; width: parent.width }
        }
    }
    Component {
        id: destructiveDialogComponent
        Dialog {
            x: 200; y: 150; width: 420
            modal: true
            title: "Usuń"
            footer: DialogButtonBox {
                Button { text: "Usuń"; DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole }
                Button { text: "Anuluj"; DialogButtonBox.buttonRole: DialogButtonBox.RejectRole }
            }
        }
    }
    Component { id: popupComponent; Popup { x: 300; y: 200; width: 200; height: 100 } }
    Component {
        id: menuComponent
        Menu {
            x: 40; y: 40
            property alias openAction: openAction
            property alias checkItem: checkItem
            property alias sub: sub
            MenuItem { action: Action { id: openAction; text: "&Otwórz"; shortcut: "Ctrl+O" } }
            MenuItem { text: "Za&pisz && zamknij" }
            MenuSeparator {}
            MenuItem { id: checkItem; text: "Pokaż pasek"; checkable: true; checked: true }
            Menu {
                id: sub
                title: "&Eksportuj"
                MenuItem { text: "PDF" }
                MenuItem { text: "PNG" }
            }
            MenuItem { text: "Niedostępne"; enabled: false }
        }
    }

    // --- creation -------------------------------------------------------------------

    function test_01_creation_data() {
        return [
            { tag: "Dialog", component: dialogComponent },
            { tag: "Menu", component: menuComponent },
            { tag: "Popup", component: popupComponent }
        ]
    }
    function test_01_creation(data) {
        const c = createTemporaryObject(data.component, stage)
        verify(c, data.tag + " created")
        verify(String(c).indexOf(data.tag) === 0, String(c) + " comes from the TuxonUI style")
    }

    // --- Dialog -----------------------------------------------------------------------

    function test_10_dialogLook_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_10_dialogLook(data) {
        setScheme(data.scheme)
        const d = createTemporaryObject(dialogComponent, stage)
        d.open()
        tryCompare(d, "opened", true)
        wait(0)
        const image = grabImage(tc)
        // Modal: the page under the dialog is dimmed by surface.scrim.
        verifyColor(image.pixel(4, 4), over(tok("surface.scrim"), tok("surface.base")),
                    "modal dialog dims the page with surface.scrim")
        const bg = d.background
        const inside = bg.mapToItem(tc, bg.width / 2, Theme.foundation.radius.surface + 2)
        verifyColor(image.pixel(inside.x, inside.y), tok("surface.overlay"), "dialog surface")
        const edge = bg.mapToItem(tc, bg.width / 2, 0)
        verifyColor(image.pixel(edge.x, edge.y), tok("border.default"), "dialog border")
        compare(bg.radius, Theme.foundation.radius.surface, "radius.surface")
        // Title: heading role, text.primary; accept button is the accent button.
        compare(d.header.contentItem.font.pixelSize, Typography.heading.pixelSize, "title: heading role")
        compare(d.header.contentItem.Accessible.role, Accessible.Heading)
        compare(d.header.contentItem.color, tok("text.primary"))
        const ok = d.standardButton(Dialog.Ok)
        const cancel = d.standardButton(Dialog.Cancel)
        verify(ok.highlighted, "AcceptRole: accent button")
        verify(!cancel.highlighted, "RejectRole: standard button")
        const okFill = ok.mapToItem(tc, ok.width / 2, 2)
        verifyColor(image.pixel(okFill.x, okFill.y), tok("accent.primary"), "accept button fill")
        d.close()
    }

    function test_11_dialogFocusAndEscape() {
        const d = createTemporaryObject(dialogComponent, stage)
        const rejected = createTemporaryObject(signalSpy, tc, { target: d, signalName: "rejected" })
        d.open()
        tryCompare(d, "opened", true)
        const cancel = d.standardButton(Dialog.Cancel)
        tryVerify(() => cancel.activeFocus, 1000, "focus on the safe button (RejectRole)")
        verify(cancel.visualFocus, "keyboard focus ring on the safe button")
        keyClick(Qt.Key_Escape)
        compare(rejected.count, 1, "Escape rejects")
        tryCompare(d, "visible", false)
        // Reopened: the ring is shown again.
        d.open()
        tryCompare(d, "opened", true)
        tryVerify(() => cancel.activeFocus && cancel.visualFocus, 1000, "reopened: focus ring on the safe button")
        d.close()
    }

    function test_12_dialogKeepsContentFocus() {
        const d = createTemporaryObject(fieldDialogComponent, stage)
        d.open()
        tryCompare(d, "opened", true)
        const field = d.contentItem.children[0]
        verify(field.activeFocus, "a field with focus: true keeps the focus")
        d.close()
    }

    function test_13_dialogDestructive() {
        const d = createTemporaryObject(destructiveDialogComponent, stage)
        d.open()
        tryCompare(d, "opened", true)
        const box = d.footer
        let destructive = null, cancel = null
        for (let i = 0; i < box.count; ++i) {
            const b = box.itemAt(i)
            if (b.text === "Usuń")
                destructive = b
            else
                cancel = b
        }
        verify(destructive._tuxonDestructive, "DestructiveRole: destructive button")
        verify(!destructive.highlighted, "destructive button is not the accent button")
        tryVerify(() => cancel.activeFocus, 1000, "focus on Cancel, not on the destructive button")
        const discarded = createTemporaryObject(signalSpy, tc, { target: d, signalName: "discarded" })
        mouseClick(destructive)
        compare(discarded.count, 1, "the destructive button discards")
        tryCompare(d, "visible", false)
    }

    function test_14_modelessNotDimmed() {
        const d = createTemporaryObject(dialogComponent, stage, { modal: false, dim: true })
        d.open()
        tryCompare(d, "opened", true)
        wait(0)
        verifyColor(grabImage(tc).pixel(4, 4), tok("surface.base"), "modeless dialog: no dimming")
        d.close()
    }

    function test_15_popupScrim_data() {
        return [
            { tag: "modal-light", scheme: "light", modal: true },
            { tag: "modal-dark", scheme: "dark", modal: true },
            { tag: "modeless-dim", scheme: "light", modal: false }
        ]
    }
    function test_15_popupScrim(data) {
        setScheme(data.scheme)
        const p = createTemporaryObject(popupComponent, stage, { modal: data.modal, dim: true })
        p.open()
        tryCompare(p, "opened", true)
        wait(0)
        const expected = data.modal ? over(tok("surface.scrim"), tok("surface.base")) : tok("surface.base")
        verifyColor(grabImage(tc).pixel(4, 4), expected, data.modal ? "modal: surface.scrim" : "modeless: no dimming")
        p.close()
    }

    function test_16_dialogTextScale() {
        const d = createTemporaryObject(dialogComponent, stage)
        d.open()
        tryCompare(d, "opened", true)
        const before = d.header.implicitHeight
        const button = d.standardButton(Dialog.Ok)
        const buttonBefore = button.implicitHeight
        Theme.textScale = 2.0
        wait(0)
        compare(d.header.contentItem.font.pixelSize, Typography.heading.pixelSize)
        verify(d.header.implicitHeight > before, "title grows with the text scale")
        verify(button.implicitHeight > buttonBefore, "buttons grow with the text scale")
        verify(d.footer.implicitHeight >= button.implicitHeight, "button row holds the grown buttons")
        d.close()
    }

    // --- Menu -------------------------------------------------------------------------

    function menuItem(menu, i) {
        return menu.itemAt(i)
    }

    function test_20_menuLook_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_20_menuLook(data) {
        setScheme(data.scheme)
        const m = createTemporaryObject(menuComponent, stage)
        m.open()
        tryCompare(m, "opened", true)
        keyClick(Qt.Key_Down)
        wait(0)
        const image = grabImage(tc)
        verifyColor(image.pixel(tc.width - 2, tc.height - 2), tok("surface.base"), "menu: page not dimmed")
        const bg = m.background
        const edge = bg.mapToItem(tc, bg.width / 2, 0)
        verifyColor(image.pixel(edge.x, edge.y), tok("border.default"), "menu border")
        compare(bg.color, tok("surface.overlay"))
        compare(bg.radius, Theme.foundation.radius.card)
        // The highlighted item (keyboard) has the hover layer; its text stays
        // text.primary with >= 4.5:1 on it (R-10).
        const first = menuItem(m, 0)
        verify(first.highlighted, "Down highlights the first item")
        const p = first.mapToItem(tc, first.width - 4, 3)
        verifyColor(image.pixel(p.x, p.y), tok("state.hover"), "highlighted item: state.hover")
        const label = first.contentItem.children[1]
        compare(label.color, tok("text.primary"))
        const ratio = contrast(tok("text.primary"), tok("state.hover"))
        report("MenuItem", "highlighted", tok("text.primary"), tok("state.hover"), ratio, 4.5)
        verify(ratio >= 4.5)
        // Separator line.
        const sep = menuItem(m, 2)
        compare(sep.contentItem.color, tok("border.default"))
        compare(sep.contentItem.height, Theme.foundation.border.width)
        // Disabled item.
        const off = menuItem(m, 5)
        compare(off.contentItem.children[1].color, tok("text.disabled"))
        m.close()
    }

    function test_21_menuItemParts() {
        const m = createTemporaryObject(menuComponent, stage)
        m.open()
        tryCompare(m, "opened", true)
        const first = menuItem(m, 0)
        compare(first.contentItem.children[1].text, "<u>O</u>twórz", "mnemonic letter underlined")
        compare(first.Accessible.name, "Otwórz", "accessible name without the marker")
        compare(first._tuxonShortcut, "Ctrl+O", "shortcut shown")
        const shortcut = first.contentItem.children[2]
        verify(shortcut.visible)
        compare(shortcut.color, tok("text.secondary"))
        const second = menuItem(m, 1)
        compare(second.contentItem.children[1].text, "Za<u>p</u>isz &amp; zamknij", "&& is a literal &")
        compare(second.Accessible.name, "Zapisz & zamknij")
        const check = menuItem(m, 3)
        verify(check.indicator.visible, "checked item shows the check mark")
        check.checked = false
        verify(!check.indicator.visible)
        const subItem = menuItem(m, 4)
        verify(subItem.arrow.visible, "submenu item shows a chevron")
        compare(subItem.arrow.kind, "chevronRight")
        verify(!first.arrow.visible)
        compare(first.implicitHeight, Theme.foundation.size.standard)
        m.close()
    }

    function test_22_menuKeyboard() {
        const m = createTemporaryObject(menuComponent, stage)
        const triggered = createTemporaryObject(signalSpy, tc, { target: m.openAction, signalName: "triggered" })
        m.open()
        tryCompare(m, "opened", true)
        // Submenu: Right opens it, Left closes it.
        for (let i = 0; i < 4; ++i)
            keyClick(Qt.Key_Down)
        verify(menuItem(m, 4).highlighted, "the submenu item is highlighted")
        keyClick(Qt.Key_Right)
        tryCompare(m.sub, "opened", true)
        keyClick(Qt.Key_Left)
        tryCompare(m.sub, "visible", false)
        verify(m.visible, "Left closes only the submenu")
        // Enter triggers the highlighted item.
        for (let i = 0; i < 4 && !menuItem(m, 0).highlighted; ++i)
            keyClick(Qt.Key_Up)
        verify(menuItem(m, 0).highlighted, "Up moves back to the first item, over the separator")
        keyClick(Qt.Key_Return)
        compare(triggered.count, 1, "Return triggers the action")
        tryCompare(m, "visible", false)
        // Escape closes.
        m.open()
        tryCompare(m, "opened", true)
        keyClick(Qt.Key_Escape)
        tryCompare(m, "visible", false)
    }

    function test_22b_menuMnemonic() {
        const m = createTemporaryObject(menuComponent, stage)
        const triggered = createTemporaryObject(signalSpy, tc, { target: m.openAction, signalName: "triggered" })
        m.open()
        tryCompare(m, "opened", true)
        keyClick(Qt.Key_O)
        compare(triggered.count, 1, "the mnemonic letter triggers the item")
    }

    function test_23_menuTextScale() {
        const m = createTemporaryObject(menuComponent, stage)
        m.open()
        tryCompare(m, "opened", true)
        const first = menuItem(m, 0)
        Theme.textScale = 2.0
        wait(0)
        compare(first.font.pixelSize, Typography.body.pixelSize)
        verify(first.implicitHeight > Theme.foundation.size.standard, "item grows with the text scale")
        m.close()
    }
}

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI
import Tuxon.UI.Components
import QtQuick.Layouts

// Tests of Tuxon.UI.Components (M55.4): creation, rendered colours against
// the state → token tables of docs/design-language/components/COMPONENTS-P1.md,
// keyboard, accessibility properties, text scale and reduced motion.
TestCase {
    id: tc
    name: "Components"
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

    function initTestCase() {
        Theme.reducedMotion = true
    }
    function init() {
        failOnWarning(/.*/)
        Theme.textScale = 1.0
        Theme.reducedMotion = true
        Theme.mode = Theme.Mode.Light
        stage.color = Qt.binding(() => Theme.colors.surface.base)
        mouseMove(stage, 1, 1)
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
        Theme.textScale = 1.0
    }

    Component { id: signalSpy; SignalSpy {} }

    // --- ListHeader ----------------------------------------------------------------------

    Component {
        id: headerComponent
        ListHeader {
            x: 40; y: 40; width: 500
            ListHeaderColumn { title: "Nazwa"; sortable: true }
            ListHeaderColumn { title: "Rozmiar"; preferredWidth: 120; sortable: true }
            ListHeaderColumn { title: "Stan"; preferredWidth: 100 }
        }
    }
    function cellOf(header, i) {
        for (const child of header.children)
            if (child.index === i && child.modelData !== undefined)
                return child
        return null
    }
    function test_10_listHeaderLayout() {
        const h = createTemporaryObject(headerComponent, stage)
        compare(h.columnWidth(1), 120)
        compare(h.columnWidth(0), 500 - 120 - 100, "a column of width 0 takes the rest")
        compare(h.columnX(2), 500 - 100)
        verify(h.height >= Theme.foundation.size.compact)
        h.LayoutMirroring.enabled = true
        compare(h.columnX(0), 100 + 120, "RTL: the first column is on the right")
    }
    function test_11_listHeaderSort() {
        const h = createTemporaryObject(headerComponent, stage)
        const spy = createTemporaryObject(signalSpy, tc, { target: h, signalName: "sortRequested" })
        const name = cellOf(h, 0), size = cellOf(h, 1), state = cellOf(h, 2)
        verify(name && size && state)
        compare(name.Accessible.role, Accessible.ColumnHeader)
        compare(name.Accessible.name, "Nazwa")
        compare(name.Accessible.description, "", "not sorted")
        mouseClick(name)
        compare(h.sortColumn, 0)
        compare(h.sortOrder, Qt.AscendingOrder)
        compare(spy.signalArguments[0][0], 0)
        compare(name.Accessible.description, h.ascendingText, "sort order announced")
        mouseClick(name)
        compare(h.sortOrder, Qt.DescendingOrder, "second activation reverses the order")
        compare(name.Accessible.description, h.descendingText)
        // Keyboard: sortable cells take the focus, Space and Enter activate.
        size.forceActiveFocus(Qt.TabFocusReason)
        verify(size.visualFocus)
        keyClick(Qt.Key_Return)
        compare(h.sortColumn, 1)
        compare(h.sortOrder, Qt.AscendingOrder, "another column starts ascending")
        keyClick(Qt.Key_Space)
        compare(h.sortOrder, Qt.DescendingOrder)
        compare(state.focusPolicy, Qt.NoFocus, "a column that cannot be sorted takes no focus")
        mouseClick(state)
        compare(h.sortColumn, 1, "a column that cannot be sorted ignores clicks")
        compare(spy.count, 4)
    }
    function test_12_listHeaderColors_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_12_listHeaderColors(data) {
        setScheme(data.scheme)
        const h = createTemporaryObject(headerComponent, stage, { sortColumn: 1 })
        const name = cellOf(h, 0), size = cellOf(h, 1)
        let image = grabImage(stage)
        const bg = tok("surface.base")
        const plain = strongestPixel(image, Qt.rect(h.x + name.x, h.y, name.width, h.height - 2), bg)
        verifyColor(plain, tok("text.secondary"), "caption", 24)
        const sorted = strongestPixel(image, Qt.rect(h.x + size.x, h.y, size.width, h.height - 2), bg)
        verifyColor(sorted, tok("text.primary"), "sorted column", 24)
        verifyColor(image.pixel(h.x + 5, h.y + h.height - 1), tok("border.default"), "separator")
        mouseMove(name, name.width / 2, name.height / 2)
        wait(0)
        image = grabImage(stage)
        const hoverBg = image.pixel(h.x + name.x + name.width - 6, h.y + h.height / 2)
        verifyColor(hoverBg, tok("state.hover"), "hover layer")
        const hoverText = strongestPixel(image, Qt.rect(h.x + name.x, h.y + 3, name.width / 2, h.height - 6), hoverBg)
        verifyColor(hoverText, tok("text.primary"), "R-10: caption on state.hover is text.primary", 24)
        const ratio = contrast(hoverText, hoverBg)
        report("ListHeader", "hover caption", hoverText, hoverBg, ratio, 4.5)
        verify(ratio >= 4.5)
    }

    // --- Card, PageHeader, Section (P1-B) ------------------------------------------------

    Component {
        id: cardComponent
        Card {
            x: 40; y: 40; width: 320
            title: "Karta żółwia"
            description: "Opis karty"
            Label { text: "Treść"; Layout.fillWidth: true }
        }
    }
    Component {
        id: pageHeaderComponent
        PageHeader {
            x: 40; y: 40; width: 600
            title: "Ustawienia"
            subtitle: "Wygląd i zachowanie"
            Button { text: "Zapisz" }
        }
    }
    Component {
        id: sectionComponent
        Section {
            x: 40; y: 40; width: 400
            title: "Sekcja"
            description: "Opis sekcji"
            Label { text: "Treść" }
        }
    }

    function test_20_card_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_20_card(data) {
        setScheme(data.scheme)
        stage.color = tok("background.primary")
        const c = createTemporaryObject(cardComponent, stage)
        wait(0)
        const image = grabImage(stage)
        verifyColor(image.pixel(c.x + c.width / 2, c.y + 2), tok("surface.base"), "card: surface.base")
        compare(c.radius, Theme.foundation.radius.card)
        compare(c.border.width, 0, "Opaque: no border")
        const title = c.children[0].children[0].children[0]
        const description = c.children[0].children[0].children[1]
        compare(title.font.pixelSize, Typography.heading.pixelSize, "title: heading role")
        compare(title.Accessible.role, Accessible.Heading)
        compare(description.color, tok("text.secondary"))
        const content = c.children[0].children[1].children[0]
        compare(content.mapToItem(c, 0, 0).x, Theme.foundation.space.lg, "margin space.lg")
        verify(Math.abs(content.width - (c.width - 2 * Theme.foundation.space.lg)) < 1, "content fills the width")
        const ratio = contrast(tok("text.secondary"), tok("surface.base"))
        report("Card", "description", tok("text.secondary"), tok("surface.base"), ratio, 4.5)
        verify(ratio >= 4.5)
    }

    function test_21_pageHeaderAndSection() {
        const h = createTemporaryObject(pageHeaderComponent, stage)
        wait(0)
        const titleColumn = h.children[0].children[0]
        const title = titleColumn.children[0]
        compare(title.font.pixelSize, Typography.title.pixelSize, "page title: title role")
        compare(title.Accessible.role, Accessible.Heading)
        compare(h.level, 1)
        compare(titleColumn.children[1].color, tok("text.secondary"))
        const actions = h.children[0].children[1]
        const button = actions.children[0]
        const end = button.mapToItem(h, button.width, 0).x
        verify(Math.abs(end - h.width) < 1, "actions aligned at the end: " + end)
        const s = createTemporaryObject(sectionComponent, stage, { y: 200 })
        wait(0)
        const heading = s.children[0].children[0].children[0]
        compare(heading.font.pixelSize, Typography.heading.pixelSize, "section: heading role")
        compare(heading.Accessible.role, Accessible.Heading)
        compare(s.level, 2)
        Theme.textScale = 2.0
        wait(0)
        compare(title.font.pixelSize, Typography.title.pixelSize, "page title follows the text scale")
        compare(heading.font.pixelSize, Typography.heading.pixelSize)
    }

    // --- NavigationItem, NavigationSidebar --------------------------------------------------

    readonly property var navModel: [
        { title: "Start", iconName: "go-home-symbolic" },
        { title: "Pliki", iconName: "folder-symbolic" },
        { title: "Ustawienia", iconName: "preferences-system-symbolic" },
        { title: "Pomoc", iconName: "help-browser-symbolic" }
    ]
    Component {
        id: sidebarComponent
        NavigationSidebar { x: 0; y: 0; height: 400; title: "Nawigacja"; model: tc.navModel; currentIndex: 1 }
    }
    Component {
        id: navItemComponent
        NavigationItem { x: 40; y: 40; width: 200; text: "Pliki"; icon.name: "folder-symbolic" }
    }

    function test_30_navigationItem_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_30_navigationItem(data) {
        setScheme(data.scheme)
        const n = createTemporaryObject(navItemComponent, stage, { current: true })
        wait(0)
        const image = grabImage(stage)
        verifyColor(image.pixel(n.x + n.width / 2, n.y + 2), tok("state.selected"), "current: state.selected")
        verifyColor(image.pixel(n.x + Theme.foundation.space.xs + 1, n.y + n.height / 2), tok("state.indicator"),
                    "current: indicator bar (R-08)")
        compare(n.Accessible.role, Accessible.PageTab)
        verify(n.Accessible.selected)
        n.compact = true
        compare(n.implicitWidth, Theme.foundation.size.standard + 2 * Theme.foundation.space.xs, "compact width")
        compare(n.Accessible.name, "Pliki", "compact keeps the accessible name")
        compare(n.ToolTip.text, "Pliki")
        n.width = n.implicitWidth
        mouseMove(n, n.width / 2, n.height / 2)
        tryVerify(() => n.ToolTip.visible, 3000, "compact: tool tip on hover")
    }

    function test_31_sidebarKeyboard() {
        const sb = createTemporaryObject(sidebarComponent, stage)
        const activated = createTemporaryObject(signalSpy, tc, { target: sb, signalName: "activated" })
        wait(0)
        verifyColor(grabImage(stage).pixel(2, sb.height - 2), tok("background.secondary"), "sidebar background")
        const widest = sb.contentItem.children[1].children[0]
        verify(widest.width > 0 && sb.implicitWidth >= widest.width, "implicit width from the widest entry")
        sb.forceActiveFocus(Qt.TabFocusReason)
        const list = sb.contentItem.children[2]
        compare(sb._tuxonIndicated, 1, "indication starts at the current entry")
        verify(list.itemAtIndex(1)._tuxonFocusRing, "focus ring on the indicated entry")
        keyClick(Qt.Key_Down)
        compare(sb._tuxonIndicated, 2)
        verify(list.itemAtIndex(2)._tuxonFocusRing && !list.itemAtIndex(1)._tuxonFocusRing)
        compare(sb.currentIndex, 1, "moving the indication does not navigate")
        keyClick(Qt.Key_End)
        compare(sb._tuxonIndicated, 3)
        keyClick(Qt.Key_Down)
        compare(sb._tuxonIndicated, 3, "End of the list")
        keyClick(Qt.Key_Home)
        compare(sb._tuxonIndicated, 0)
        keyClick(Qt.Key_Return)
        compare(sb.currentIndex, 0)
        compare(activated.count, 1)
        compare(activated.signalArguments[0][0], 0)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Space)
        compare(sb.currentIndex, 1, "Space activates")
        verify(list.itemAtIndex(1).current)
        mouseClick(list.itemAtIndex(3))
        compare(sb.currentIndex, 3, "click activates")
        compare(activated.count, 3)
        compare(sb.Accessible.role, Accessible.PageTabList)
    }

    function test_32_sidebarCompact() {
        const sb = createTemporaryObject(sidebarComponent, stage)
        wait(0)
        const wide = sb.implicitWidth
        verify(!sb.effectiveCompact)
        sb.compactBelowWidth = tc.width + 100
        verify(sb.effectiveCompact, "compact below the window width threshold")
        tryVerify(() => sb.implicitWidth < wide, 1000, "compact sidebar is narrower (the column is laid out on polish)")
        const list = sb.contentItem.children[2]
        verify(list.itemAtIndex(0).compact)
        sb.compactBelowWidth = 0
        verify(!sb.effectiveCompact)
    }

    // --- SearchField --------------------------------------------------------------------------

    Component {
        id: searchComponent
        SearchField { x: 40; y: 40; width: 260; placeholderText: "Szukaj" }
    }

    function test_40_searchField_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_40_searchField(data) {
        setScheme(data.scheme)
        const f = createTemporaryObject(searchComponent, stage)
        wait(0)
        const image = grabImage(stage)
        // Looks like the P0 TextField: surface.inset with a border.control boundary.
        verifyColor(image.pixel(f.x + f.width / 2, f.y + 3), tok("surface.inset"), "field fill")
        verifyColor(image.pixel(f.x, f.y + f.height / 2), tok("border.control"), "field boundary")
        const glyph = strongestPixel(image, Qt.rect(f.x + Theme.foundation.space.md, f.y + 4,
                                                   Theme.foundation.size.icon, f.height - 8), tok("surface.inset"))
        verifyColor(glyph, tok("text.secondary"), "search glyph: text.secondary", 24)
        verify(f.leftPadding > Theme.foundation.space.md + Theme.foundation.size.icon, "text starts after the glyph")
        compare(f.Accessible.role, Accessible.EditableText)
        compare(f.Accessible.name, "Szukaj")
    }

    function test_41_searchFieldKeyboard() {
        const f = createTemporaryObject(searchComponent, stage)
        const cleared = createTemporaryObject(signalSpy, tc, { target: f, signalName: "cleared" })
        const results = createTemporaryObject(signalSpy, tc, { target: f, signalName: "moveToResults" })
        const clearButton = f.children[f.children.length - 1]
        verify(!clearButton.visible, "no clear button without text")
        f.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Z)
        keyClick(Qt.Key_A)
        compare(f.text, "za")
        verify(clearButton.visible, "clear button with text")
        compare(clearButton.Accessible.name, "Clear")
        compare(clearButton.focusPolicy, Qt.NoFocus)
        keyClick(Qt.Key_Down)
        compare(results.count, 1, "Down moves to the results")
        keyClick(Qt.Key_Escape)
        compare(f.text, "", "Escape clears the text")
        compare(cleared.count, 1)
        keyClick(Qt.Key_Escape)
        compare(cleared.count, 1, "Escape without text does nothing")
        keyClick(Qt.Key_B)
        mouseClick(clearButton)
        compare(f.text, "")
        compare(cleared.count, 2, "clear button clears")
        verify(f.activeFocus, "focus stays in the field")
        f.clearButtonText = "Wyczyść"
        compare(clearButton.Accessible.name, "Wyczyść")
    }

    function test_42_searchFieldMirrored() {
        const f = createTemporaryObject(searchComponent, stage, { "LayoutMirroring.enabled": true, text: "abc" })
        wait(0)
        const clearButton = f.children[f.children.length - 1]
        verify(clearButton.x < f.width / 2, "RTL: clear button at the start edge (left)")
        verify(f.rightPadding > Theme.foundation.space.md + Theme.foundation.size.icon, "RTL: glyph on the right")
    }

    // --- SegmentedControl ---------------------------------------------------------------------

    Component {
        id: segmentedComponent
        SegmentedControl {
            x: 40; y: 40
            model: [{ title: "Dzień" }, { title: "Tydzień" }, { title: "Miesiąc" }]
            currentIndex: 1
        }
    }

    function segmentOf(control, i) {
        return control.contentItem.children[i]
    }

    function test_50_segmented_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_50_segmented(data) {
        setScheme(data.scheme)
        const c = createTemporaryObject(segmentedComponent, stage)
        wait(0)
        const image = grabImage(stage)
        verifyColor(image.pixel(c.x + 2, c.y + c.height / 2), tok("surface.inset"), "container: surface.inset")
        verifyColor(image.pixel(c.x + c.width / 2, c.y), tok("border.control"), "container: border.control")
        const selected = segmentOf(c, 1)
        const p = selected.mapToItem(stage, selected.width / 2, 2)
        verifyColor(image.pixel(p.x, p.y), tok("accent.primary"), "selected segment: accent.primary")
        const label = strongestPixel(image, Qt.rect(selected.mapToItem(stage, 0, 0).x + 4,
                                                   selected.mapToItem(stage, 0, 0).y + 4,
                                                   selected.width - 8, selected.height - 8), tok("accent.primary"))
        verifyColor(label, tok("accent.foreground"), "selected segment text: accent.foreground", 24)
        const other = segmentOf(c, 0)
        const q = other.mapToItem(stage, other.width / 2, 3)
        verifyColor(image.pixel(q.x, q.y), tok("surface.inset"), "other segment: flat")
        mouseMove(other, other.width / 2, other.height / 2)
        wait(0)
        verifyColor(grabImage(stage).pixel(q.x, q.y), tok("state.hover"), "hover: state.hover")
        compare(c.Accessible.role, Accessible.Grouping)
        compare(selected.Accessible.role, Accessible.RadioButton)
        verify(selected.Accessible.checked && !other.Accessible.checked)
    }

    function test_51_segmentedKeyboard() {
        const c = createTemporaryObject(segmentedComponent, stage)
        const activated = createTemporaryObject(signalSpy, tc, { target: c, signalName: "activated" })
        c.forceActiveFocus(Qt.TabFocusReason)
        verify(c.visualFocus)
        const ring = segmentOf(c, 1).children[segmentOf(c, 1).children.length - 1]
        verify(ring.visible, "focus ring on the selected segment")
        keyClick(Qt.Key_Right)
        compare(c.currentIndex, 2)
        keyClick(Qt.Key_Right)
        compare(c.currentIndex, 2, "last segment")
        keyClick(Qt.Key_Home)
        compare(c.currentIndex, 0)
        keyClick(Qt.Key_Left)
        compare(c.currentIndex, 0)
        keyClick(Qt.Key_End)
        compare(c.currentIndex, 2)
        compare(activated.count, 3, "activated only on a change")
        mouseClick(segmentOf(c, 1))
        compare(c.currentIndex, 1)
        compare(activated.count, 4)
        verify(!segmentOf(c, 0).activeFocusOnTab, "segments are not separate Tab stops")
        c.LayoutMirroring.enabled = true
        keyClick(Qt.Key_Left)
        compare(c.currentIndex, 2, "RTL: Left moves forward")
    }

    ListModel {
        id: segmentListModel
        ListElement { title: "Lista"; iconName: "view-list-symbolic" }
        ListElement { title: "Siatka"; iconName: "view-grid-symbolic" }
    }
    function test_51b_segmentedModels() {
        const strings = createTemporaryObject(segmentedComponent, stage, { model: ["A", "B", "C", "D"] })
        compare(strings.count, 4)
        compare(segmentOf(strings, 3).text, "D", "a list of texts")
        const listModel = createTemporaryObject(segmentedComponent, stage, { y: 120, model: segmentListModel })
        compare(listModel.count, 2)
        compare(segmentOf(listModel, 1).text, "Siatka", "a ListModel")
        compare(segmentOf(listModel, 1).icon.name, "view-grid-symbolic")
        compare(segmentOf(listModel, 0).icon.name, "view-list-symbolic")
        const sb = createTemporaryObject(sidebarComponent, stage, { model: segmentListModel, currentIndex: 0 })
        compare(sb.count, 2)
        compare(sb.contentItem.children[2].itemAtIndex(1).text, "Siatka", "sidebar with a ListModel")
    }

    function test_51c_segmentedDisabled() {
        const c = createTemporaryObject(segmentedComponent, stage, { enabled: false })
        wait(0)
        const image = grabImage(stage)
        verifyColor(image.pixel(c.x + c.width / 2, c.y), tok("border.subtle"), "disabled container: border.subtle")
        const selected = segmentOf(c, 1)
        const p = selected.mapToItem(stage, selected.width / 2, 0)
        verifyColor(image.pixel(p.x, p.y), tok("border.default"), "disabled selected segment: border.default")
        const label = strongestPixel(image, Qt.rect(selected.mapToItem(stage, 0, 0).x + 4, selected.mapToItem(stage, 0, 0).y + 4,
                                                   selected.width - 8, selected.height - 8), tok("state.disabled"))
        verifyColor(label, tok("text.disabled"), "disabled text", 24)
    }

    function test_52_segmentedBoundary_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const surface of ["background.primary", "background.secondary", "surface.base",
                                   "surface.raised", "surface.inset", "surface.overlay"])
                rows.push({ tag: surface + "-" + scheme, scheme, surface })
        return rows
    }
    function test_52_segmentedBoundary(data) {
        setScheme(data.scheme)
        stage.color = tok(data.surface)
        const c = createTemporaryObject(segmentedComponent, stage)
        wait(0)
        const edge = grabImage(stage).pixel(c.x + c.width / 2, c.y)
        verifyColor(edge, tok("border.control"), "container boundary")
        const ratio = contrast(edge, tok(data.surface))
        report("SegmentedControl", "boundary on " + data.surface, edge, tok(data.surface), ratio, 3)
        verify(ratio >= 3, "R-04 boundary >= 3:1")
    }

    // --- InfoBanner (P1-C) --------------------------------------------------------------------

    Component {
        id: bannerComponent
        InfoBanner {
            x: 40; y: 40; width: 520
            title: "Aktualizacja gotowa"
            text: "Uruchom ponownie komputer, aby dokończyć instalację."
        }
    }

    function test_60_infoBanner_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const kind of ["Info", "Success", "Warning", "Error"])
                rows.push({ tag: kind + "-" + scheme, scheme, kind })
        return rows
    }
    function test_60_infoBanner(data) {
        setScheme(data.scheme)
        const type = { Info: InfoBanner.Info, Success: InfoBanner.Success,
                       Warning: InfoBanner.Warning, Error: InfoBanner.Error }[data.kind]
        const key = data.kind.toLowerCase()
        const b = createTemporaryObject(bannerComponent, stage, { type: type })
        wait(0)
        const image = grabImage(stage)
        const surface = tok("status." + key + ".surface")
        const value = tok("status." + key + ".value")
        verifyColor(image.pixel(b.x + b.width - 4, b.y + b.height / 2), surface, "banner: status surface")
        verifyColor(image.pixel(b.x + Theme.foundation.space.xs + 1, b.y + b.height / 2), value, "start bar: status value")
        compare(b.radius, Theme.foundation.radius.item)
        // Glyph in the status colour.
        const row = b.children[1]
        const glyph = row.children[0]
        compare(glyph.status, key)
        const g = glyph.mapToItem(stage, 0, 0)
        const mark = strongestPixel(image, Qt.rect(g.x, g.y, glyph.width, glyph.height), surface)
        verifyColor(mark, value, "glyph: status value", 24)
        // Texts: text.primary, >= 4.5:1 on the status surface.
        const title = row.children[1].children[0]
        compare(title.color, tok("text.primary"))
        compare(title.font.pixelSize, Typography.body.pixelSize, "title: body role")
        const ratio = contrast(tok("text.primary"), surface)
        report("InfoBanner", data.kind + " text", tok("text.primary"), surface, ratio, 4.5)
        verify(ratio >= 4.5)
        const ratioGlyph = contrast(value, surface)
        report("InfoBanner", data.kind + " glyph", value, surface, ratioGlyph, 3)
        verify(ratioGlyph >= 3, "glyph and bar >= 3:1")
        compare(b.Accessible.role, data.kind === "Warning" || data.kind === "Error"
                ? Accessible.AlertMessage : Accessible.StaticText)
        compare(b.Accessible.name, "Aktualizacja gotowa. Uruchom ponownie komputer, aby dokończyć instalację.")
    }

    function test_61_infoBannerActions() {
        const b = createTemporaryObject(bannerComponent, stage, { actionText: "Uruchom ponownie", closable: true })
        const action = createTemporaryObject(signalSpy, tc, { target: b, signalName: "actionTriggered" })
        const closed = createTemporaryObject(signalSpy, tc, { target: b, signalName: "closed" })
        wait(0)
        const row = b.children[1]
        const button = row.children[2]
        const close = row.children[3]
        verify(button.visible && close.visible)
        compare(close.Accessible.name, "Close")
        b.closeButtonText = "Zamknij"
        compare(close.Accessible.name, "Zamknij")
        mouseClick(button)
        compare(action.count, 1)
        mouseClick(close)
        compare(closed.count, 1)
        // Long text wraps: the banner grows.
        const before = b.implicitHeight
        b.text = "Bardzo długa treść komunikatu, która nie mieści się w jednym wierszu i musi się zawinąć w kolejnych wierszach banera, także przy dużym tekście."
        tryVerify(() => b.implicitHeight > before, 1000, "long text wraps (layout on polish)")
        Theme.textScale = 2.0
        wait(0)
        compare(row.children[1].children[1].font.pixelSize, Typography.body.pixelSize, "text follows the text scale")
    }

    // --- EmptyState, ErrorState, LoadingState, StatusIndicator --------------------------------------

    Component {
        id: emptyComponent
        EmptyState {
            x: 40; y: 40; width: 400; height: 300
            iconName: "folder-symbolic"
            title: "Brak plików"
            description: "Przeciągnij pliki tutaj albo utwórz nowy."
            actionText: "Nowy plik"
        }
    }
    Component {
        id: errorComponent
        ErrorState {
            x: 40; y: 40; width: 400; height: 300
            title: "Nie udało się wczytać"
            description: "Sprawdź połączenie z siecią."
            actionText: "Spróbuj ponownie"
        }
    }
    Component { id: loadingComponent; LoadingState { x: 40; y: 40; width: 300; height: 200; text: "Wczytywanie…" } }
    Component { id: statusComponent; StatusIndicator { x: 40; y: 40; text: "Usługa działa" } }

    function test_70_emptyState_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_70_emptyState(data) {
        setScheme(data.scheme)
        const e = createTemporaryObject(emptyComponent, stage)
        const action = createTemporaryObject(signalSpy, tc, { target: e, signalName: "actionTriggered" })
        wait(0)
        const column = e.children[0]
        const icon = column.children[0]
        verify(icon.visible)
        compare(icon.width, Theme.foundation.size.large, "icon size.large")
        compare(icon.color, tok("text.secondary"))
        verify(!column.children[1].visible, "no status glyph")
        const title = column.children[2].children[0]
        const description = column.children[2].children[1]
        compare(title.font.pixelSize, Typography.heading.pixelSize)
        compare(title.Accessible.role, Accessible.Heading)
        compare(description.color, tok("text.secondary"))
        compare(title.horizontalAlignment, Text.AlignHCenter)
        const button = column.children[3]
        mouseClick(button)
        compare(action.count, 1)
        const c = icon.mapToItem(e, icon.width / 2, 0).x
        verify(Math.abs(c - e.width / 2) < 1, "centred column")
        // Texts stay within the width.
        e.width = 160
        e.description = "Bardzo długi opis pustego stanu zawija się w obrębie szerokości komponentu."
        wait(0)
        verify(description.width <= e.width && description.lineCount > 1, "description wraps")
    }

    function test_71_errorState_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_71_errorState(data) {
        setScheme(data.scheme)
        const e = createTemporaryObject(errorComponent, stage)
        wait(0)
        const column = e.children[0]
        verify(!column.children[0].visible, "no theme icon")
        const glyph = column.children[1]
        verify(glyph.visible)
        compare(glyph.status, "error")
        compare(glyph.width, Theme.foundation.size.large)
        const image = grabImage(stage)
        const g = glyph.mapToItem(stage, 0, 0)
        const mark = strongestPixel(image, Qt.rect(g.x, g.y, glyph.width, glyph.height), tok("surface.base"))
        verifyColor(mark, tok("status.error.value"), "error glyph: status.error.value", 24)
        const ratio = contrast(tok("status.error.value"), tok("surface.base"))
        report("ErrorState", "glyph", tok("status.error.value"), tok("surface.base"), ratio, 3)
        verify(ratio >= 3)
    }

    function test_72_loadingState() {
        Theme.reducedMotion = true
        const l = createTemporaryObject(loadingComponent, stage)
        wait(0)
        const busy = l.children[0].children[0]
        const label = l.children[0].children[1]
        verify(busy.running)
        verify(!busy._tuxonAnimating, "reduced motion: static indicator")
        compare(label.color, tok("text.secondary"))
        compare(label.text, "Wczytywanie…")
        compare(l.Accessible.name, "Wczytywanie…")
        Theme.reducedMotion = false
        verify(busy._tuxonAnimating)
        l.running = false
        verify(!l.visible, "running: false hides the state")
        verify(!busy._tuxonAnimating)
    }

    function test_73_statusIndicator_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const kind of ["Success", "Warning", "Error", "Info", "Neutral"])
                rows.push({ tag: kind + "-" + scheme, scheme, kind })
        return rows
    }
    function test_73_statusIndicator(data) {
        setScheme(data.scheme)
        const type = { Success: StatusIndicator.Success, Warning: StatusIndicator.Warning, Error: StatusIndicator.Error,
                       Info: StatusIndicator.Info, Neutral: StatusIndicator.Neutral }[data.kind]
        const s = createTemporaryObject(statusComponent, stage, { type: type })
        wait(0)
        const glyph = s.children[0]
        const label = s.children[1]
        const key = data.kind.toLowerCase()
        compare(glyph.status, key)
        compare(glyph.width, Theme.foundation.space.lg, "glyph space.lg")
        const expected = data.kind === "Neutral" ? tok("text.secondary") : tok("status." + key + ".value")
        const image = grabImage(stage)
        const g = glyph.mapToItem(stage, 0, 0)
        const mark = strongestPixel(image, Qt.rect(g.x, g.y, glyph.width, glyph.height), tok("surface.base"))
        verifyColor(mark, expected, "glyph colour", 24)
        const ratio = contrast(expected, tok("surface.base"))
        report("StatusIndicator", data.kind, expected, tok("surface.base"), ratio, 3)
        verify(ratio >= 3, "glyph >= 3:1")
        compare(label.color, tok("text.primary"))
        compare(s.Accessible.role, Accessible.StaticText)
        compare(s.Accessible.name, "Usługa działa")
    }
}

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// Tests of ProgressBar and BusyIndicator of Tuxon.UI.Style (M55.4, P1-C).
// Expected colours come from docs/design-language/components/COMPONENTS-P1.md
// and are MEASURED on the rendered controls (software renderer, offscreen).
TestCase {
    id: tc
    name: "P1Progress"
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
        Theme.reducedMotion = true
        Theme.mode = Theme.Mode.Light
        stage.color = Qt.binding(() => Theme.colors.surface.base)
        mouseMove(stage, 1, 1)
    }
    function cleanupTestCase() {
        Theme.mode = Theme.Mode.System
        Theme.reducedMotion = false
        Theme.textScale = 1.0
    }

    Component { id: progressComponent; ProgressBar { x: 40; y: 40; width: 300; from: 0; to: 100; value: 50 } }
    Component { id: busyComponent; BusyIndicator { x: 40; y: 40 } }

    // Centre line of the track.
    function trackY(bar) {
        return bar.y + bar.height / 2
    }

    function test_01_creation() {
        const p = createTemporaryObject(progressComponent, stage)
        verify(String(p).indexOf("ProgressBar") === 0, String(p) + " comes from the TuxonUI style")
        const b = createTemporaryObject(busyComponent, stage)
        verify(String(b).indexOf("BusyIndicator") === 0, String(b) + " comes from the TuxonUI style")
        compare(p.implicitWidth, Theme.foundation.size.standard * 5, "default width 5 x size.standard")
        compare(p.implicitHeight, Theme.foundation.space.xs, "track space.xs")
        compare(b.implicitWidth, Theme.foundation.size.standard)
    }

    function test_10_progressDeterminate_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_10_progressDeterminate(data) {
        setScheme(data.scheme)
        const p = createTemporaryObject(progressComponent, stage)
        wait(0)
        let image = grabImage(stage)
        const y = trackY(p)
        verifyColor(image.pixel(p.x + p.width * 0.25, y), tok("accent.primary"), "filled part")
        verifyColor(image.pixel(p.x + p.width * 0.75, y), tok("border.control"), "track")
        p.value = 100
        wait(0)
        image = grabImage(stage)
        verifyColor(image.pixel(p.x + p.width - 3, y), tok("accent.primary"), "full")
        p.value = 30
        p.enabled = false
        wait(0)
        image = grabImage(stage)
        verifyColor(image.pixel(p.x + p.width * 0.1, y), tok("text.disabled"), "disabled fill")
        verifyColor(image.pixel(p.x + p.width * 0.75, y), tok("border.subtle"), "disabled track")
        compare(p.Accessible.role, Accessible.ProgressBar)
    }

    function test_11_progressMirrored() {
        const p = createTemporaryObject(progressComponent, stage, { "LayoutMirroring.enabled": true, value: 25 })
        wait(0)
        const image = grabImage(stage)
        const y = trackY(p)
        verifyColor(image.pixel(p.x + p.width * 0.9, y), tok("accent.primary"), "RTL: fill from the right")
        verifyColor(image.pixel(p.x + p.width * 0.1, y), tok("border.control"), "RTL: track on the left")
    }

    function test_12_progressIndeterminateReduced() {
        Theme.reducedMotion = true
        const p = createTemporaryObject(progressComponent, stage, { indeterminate: true })
        wait(0)
        const image = grabImage(stage)
        const y = trackY(p)
        // Static dashes: space.md of fill, space.sm of track, over the whole width.
        const period = Theme.foundation.space.md + Theme.foundation.space.sm
        let dashes = 0, gaps = 0
        for (let i = 0; i < 4; ++i) {
            const dash = image.pixel(p.x + i * period + Theme.foundation.space.md / 2, y)
            const gap = image.pixel(p.x + i * period + Theme.foundation.space.md + Theme.foundation.space.sm / 2, y)
            if (near(dash, tok("accent.primary"))) ++dashes
            if (near(gap, tok("border.control"))) ++gaps
        }
        compare(dashes, 4, "dashes in accent.primary")
        compare(gaps, 4, "gaps show the track")
        verifyColor(image.pixel(p.x + p.width - period * 2 + Theme.foundation.space.md / 2, y), tok("accent.primary"),
                    "dashes reach the end: not a determinate value")
        // The image does not change: nothing moves.
        wait(Theme.foundation.motion.normal * 2)
        const again = grabImage(stage)
        for (let x = p.x; x < p.x + p.width; x += 5)
            verify(near(again.pixel(x, y), image.pixel(x, y), 0), "reduced motion: static at x " + x)
    }

    function test_13_progressIndeterminateMoving() {
        Theme.reducedMotion = false
        const p = createTemporaryObject(progressComponent, stage, { indeterminate: true })
        const segment = p.contentItem.children[1].children[0]
        verify(segment.parent.visible, "moving segment shown")
        compare(segment.width, p.width / 3, "segment: a third of the track")
        const first = segment.travel
        tryVerify(() => Math.abs(segment.travel - first) > 1, 2000, "the segment moves")
        p.visible = false
        verify(!p._tuxonAnimating, "hidden: not animated")
        p.visible = true
        verify(p._tuxonAnimating)
        p.indeterminate = false
        verify(!p._tuxonAnimating, "determinate: not animated")
    }

    function test_20_busy_data() {
        return [{ tag: "light", scheme: "light" }, { tag: "dark", scheme: "dark" }]
    }
    function test_20_busy(data) {
        setScheme(data.scheme)
        Theme.reducedMotion = true
        const b = createTemporaryObject(busyComponent, stage)
        wait(0)
        const ring = b.contentItem
        compare(ring.children.length >= 8, true)
        let dots = 0
        for (const dot of ring.children) {
            if (dot.radius === undefined)
                continue
            ++dots
            compare(dot.width, Theme.foundation.space.sm, "dot space.sm")
            compare(dot.color, tok("accent.primary"))
        }
        compare(dots, 8, "8 dots")
        const image = grabImage(stage)
        // Head dot (top, full opacity) in accent.primary.
        verifyColor(image.pixel(b.x + b.width / 2, b.y + Theme.foundation.space.sm / 2), tok("accent.primary"), "head dot")
        compare(b.Accessible.role, Accessible.Animation)
    }

    function test_21_busyMotion() {
        Theme.reducedMotion = true
        const b = createTemporaryObject(busyComponent, stage)
        const ring = b.contentItem
        verify(!b._tuxonAnimating, "reduced motion: static dots")
        Theme.reducedMotion = false
        verify(b._tuxonAnimating, "turns when motion is allowed")
        tryVerify(() => ring.step > 0, 2000, "steps of 1/8")
        b.running = false
        verify(!ring.visible, "not running: hidden")
        verify(!b._tuxonAnimating, "not running: not animated")
    }

    function test_30_trackBoundary_data() {
        const rows = []
        for (const scheme of ["light", "dark"])
            for (const surface of tc.boundarySurfaces)
                rows.push({ tag: surface + "-" + scheme, scheme, surface })
        return rows
    }
    function test_30_trackBoundary(data) {
        setScheme(data.scheme)
        stage.color = tok(data.surface)
        const p = createTemporaryObject(progressComponent, stage)
        wait(0)
        const image = grabImage(stage)
        const track = image.pixel(p.x + p.width * 0.75, trackY(p))
        const fill = image.pixel(p.x + p.width * 0.25, trackY(p))
        const rTrack = contrast(track, tok(data.surface))
        const rFill = contrast(fill, tok(data.surface))
        report("ProgressBar", "track on " + data.surface, track, tok(data.surface), rTrack, 3)
        report("ProgressBar", "fill on " + data.surface, fill, tok(data.surface), rFill, 3)
        verify(rTrack >= 3, "track >= 3:1 (R-04)")
        verify(rFill >= 3, "fill >= 3:1")
    }
}

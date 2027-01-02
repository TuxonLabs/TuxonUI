// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtTest
import Tuxon.UI

// Regression test of the hover contract (M55.3A): the highlight fades in over
// motion.fast without a flash, stays while the pointer stays (10 s), pressing
// is immediate, a release over the control returns to hover, leaving fades
// out over motion.normal, reduced motion has no fades, disabled controls do
// not react. Colours are sampled on the rendered window.
TestCase {
    id: tc
    name: "Hover"
    width: 640
    height: 400
    visible: true
    when: windowShown

    // A tinted background, as the navigation of an application: a flat
    // control must not flash the surface colour over it.
    Rectangle {
        id: stage
        anchors.fill: parent
        color: Theme.colors.background.secondary

        Button { id: button; x: 20; y: 20; text: "Zapisz"; icon.name: "document-save-symbolic" }
        Button { id: accent; x: 160; y: 20; text: "Zapisz"; highlighted: true }
        ToolButton { id: flatTool; x: 300; y: 20; text: "Odśwież"; icon.name: "view-refresh-symbolic" }
        ToolButton { id: iconTool; x: 420; y: 20; text: "Szukaj"; icon.name: "edit-find-symbolic"; display: AbstractButton.IconOnly }
        ItemDelegate { id: row; x: 20; y: 100; width: 240; text: "Dokumenty"; icon.name: "folder-symbolic" }
        ItemDelegate { id: selectedRow; x: 300; y: 100; width: 240; text: "Obrazy"; highlighted: true }
        TextField { id: field; x: 20; y: 180; width: 240; text: "tekst w polu" }
        Button { id: disabledButton; x: 300; y: 180; text: "Nieaktywny"; enabled: false }
        ItemDelegate { id: disabledRow; x: 20; y: 260; width: 240; text: "Nieaktywny wiersz"; enabled: false }
    }

    readonly property int fast: Theme.foundation.motion.fast
    readonly property int normal: Theme.foundation.motion.normal

    function tok(path) {
        let node = Theme.colors
        for (const part of path.split("."))
            node = node[part]
        return node
    }
    function dist(a, b) {
        return Math.max(Math.abs(a.r - b.r), Math.abs(a.g - b.g), Math.abs(a.b - b.b)) * 255
    }
    function hex(c) { return c.toString().toUpperCase() }
    function sample(p) {
        return grabImage(stage).pixel(p.x, p.y)
    }
    // A point of the background of the control, outside its text and icon.
    function probeOf(c) {
        if (c === field)
            // Second pixel of the frame: the fill at rest (1 px border), the
            // border.control hover border (focus.width, Color System 1.3).
            return Qt.point(c.x + 1, c.y + c.height / 2)
        if (c === row || c === selectedRow || c === disabledRow)
            return Qt.point(c.x + c.width - 12, c.y + c.height / 2)
        return Qt.point(c.x + 3, c.y + c.height / 2)
    }
    function leaveAll() {
        mouseMove(stage, stage.width - 2, stage.height - 2)
    }

    // Samples the colour every frame for `ms`; returns [{t, c}].
    function track(p, ms) {
        const out = []
        const t0 = Date.now()
        while (Date.now() - t0 < ms) {
            wait(8)
            out.push({ t: Date.now() - t0, c: sample(p) })
        }
        return out
    }

    // Every sampled colour lies between `from` and `to` and moves towards `to`
    // (no flash of another colour), and `to` is reached in time.
    function verifyFade(frames, from, to, within, what) {
        const span = dist(from, to)
        let last = span, reachedAt = -1
        for (const f of frames) {
            const toTarget = dist(f.c, to), toStart = dist(f.c, from)
            verify(toTarget <= span + 2 && toStart <= span + 2,
                   what + ": colour " + hex(f.c) + " at " + f.t + " ms is outside " + hex(from) + " → " + hex(to))
            verify(toTarget <= last + 2, what + ": colour moves away from the target at " + f.t + " ms")
            last = toTarget
            if (reachedAt < 0 && toTarget <= 2)
                reachedAt = f.t
        }
        verify(reachedAt >= 0, what + ": target " + hex(to) + " not reached")
        verify(reachedAt <= within, what + ": target reached after " + reachedAt + " ms (limit " + within + ")")
        return reachedAt
    }

    function initTestCase() {
        Theme.mode = Theme.Mode.Light
    }
    function init() {
        failOnWarning(/.*/)
        Theme.reducedMotion = false
        leaveAll()
        wait(normal * 2)
    }
    function cleanupTestCase() {
        Theme.reducedMotion = false
        Theme.mode = Theme.Mode.System
    }

    function test_contract_data() {
        return [
            { tag: "Button", control: "button", rest: "surface.base", hover: "state.hover", pressed: "state.pressed", hold: 10000 },
            { tag: "Button accent", control: "accent", rest: "accent.primary", hover: "accent.hover", pressed: "accent.pressed", hold: 2000 },
            { tag: "ToolButton flat on tinted background", control: "flatTool", rest: "background.secondary", hover: "state.hover", pressed: "state.pressed", hold: 10000 },
            { tag: "ToolButton icon only (tooltip)", control: "iconTool", rest: "background.secondary", hover: "state.hover", pressed: "state.pressed", hold: 10000 },
            { tag: "ItemDelegate on tinted background", control: "row", rest: "background.secondary", hover: "state.hover", pressed: "state.pressed", hold: 10000 },
            { tag: "ItemDelegate selected", control: "selectedRow", rest: "state.selected", hover: "state.hover", pressed: "state.pressed", hold: 2000 },
            { tag: "TextField border", control: "field", rest: "surface.inset", hover: "border.control", pressed: "", hold: 10000 }
        ]
    }
    function test_contract(data) {
        const c = { button, accent, flatTool, iconTool, row, selectedRow, field }[data.control]
        const p = probeOf(c)
        const rest = tok(data.rest), hover = tok(data.hover)
        compare(dist(sample(p), rest) <= 2, true, "rest colour " + hex(sample(p)) + ", expected " + hex(rest))

        // Enter: fade in over motion.fast, no flash.
        mouseMove(c, c.width / 2, c.height / 2)
        const enteredAt = verifyFade(track(p, fast * 3), rest, hover, fast + 80, "enter")
        console.log("HOVER", data.tag, "enter reached in", enteredAt, "ms")

        // Stay: the highlight never fades while the pointer stays, also when
        // it moves over the icon, the text and the background of the control.
        const t0 = Date.now()
        let moved = false
        while (Date.now() - t0 < data.hold) {
            wait(250)
            if (!moved && Date.now() - t0 > data.hold / 2) {
                for (let x = 4; x < c.width - 4; x += 3)
                    mouseMove(c, x, c.height / 2)
                mouseMove(c, c.width / 2, c.height / 2)
                moved = true
            }
            const now = sample(p)
            verify(c.hovered, "hovered lost after " + (Date.now() - t0) + " ms")
            verify(dist(now, hover) <= 2, "highlight " + hex(now) + " after " + (Date.now() - t0) + " ms, expected " + hex(hover))
        }

        if (data.pressed.length > 0) {
            // Press: immediate (the next frame), release over the control:
            // back to hover at once.
            mousePress(c, c.width / 2, c.height / 2)
            wait(0) // grabImage() in sample() renders synchronously
            verify(dist(sample(p), tok(data.pressed)) <= 2, "pressed " + hex(sample(p)) + ", expected " + hex(tok(data.pressed)))
            mouseRelease(c, c.width / 2, c.height / 2)
            wait(0) // grabImage() in sample() renders synchronously
            verify(dist(sample(p), hover) <= 2, "after release " + hex(sample(p)) + ", expected hover " + hex(hover))
            verify(c.hovered, "hovered after release")
        }

        // Leave: fade out over motion.normal, not at once.
        leaveAll()
        const frames = track(p, normal * 3)
        const leftAt = verifyFade(frames, hover, rest, normal + 80, "leave")
        verify(leftAt >= normal / 3, "leave is not a fade: rest colour after " + leftAt + " ms")
        console.log("HOVER", data.tag, "leave reached in", leftAt, "ms")
    }

    function test_reducedMotion() {
        Theme.reducedMotion = true
        const p = probeOf(row)
        mouseMove(row, row.width / 2, row.height / 2)
        wait(0) // grabImage() in sample() renders synchronously
        verify(dist(sample(p), tok("state.hover")) <= 2, "reduced motion: hover at once")
        leaveAll()
        wait(0) // grabImage() in sample() renders synchronously
        verify(dist(sample(p), tok("background.secondary")) <= 2, "reduced motion: rest at once")
    }

    function test_disabledDoesNotReact() {
        for (const c of [disabledButton, disabledRow]) {
            const p = probeOf(c)
            const before = sample(p)
            mouseMove(c, c.width / 2, c.height / 2)
            wait(normal * 2)
            verify(dist(sample(p), before) <= 2, c.text + ": highlight on a disabled control")
            mousePress(c, c.width / 2, c.height / 2)
            wait(0) // grabImage() in sample() renders synchronously
            verify(dist(sample(p), before) <= 2, c.text + ": pressed on a disabled control")
            mouseRelease(c, c.width / 2, c.height / 2)
            leaveAll()
        }
    }
}

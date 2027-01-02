// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// BusyIndicator of Tuxon.UI.Style (COMPONENTS-P1.md §16): size.standard with
// 8 dots of space.sm on a circle in accent.primary with graded opacity
// (working values). A full turn takes 8 x motion.normal, in steps of 1/8;
// with reduced motion the dots stand still. Not running: not shown and not
// animated.
T.BusyIndicator {
    id: control

    // Content with padding, at least the background with insets.
    implicitWidth: Math.max(leftPadding + implicitContentWidth + rightPadding,
                            leftInset + implicitBackgroundWidth + rightInset)
    implicitHeight: Math.max(topPadding + implicitContentHeight + bottomPadding,
                             topInset + implicitBackgroundHeight + bottomInset)

    // Internal, not API: the dots turn.
    readonly property bool _tuxonAnimating: turn.running
    // Role set also when a screen reader starts after the control was created.
    Accessible.role: Accessible.Animation

    contentItem: Item {
        id: ring

        // Dot at the head of the turn (0..7).
        property int step
        readonly property real dot: Theme.foundation.space.sm

        implicitWidth: Theme.foundation.size.standard
        implicitHeight: Theme.foundation.size.standard
        visible: control.running

        NumberAnimation on step {
            id: turn
            from: 0
            to: 8
            duration: 8 * Theme.foundation.motion.normal
            loops: Animation.Infinite
            running: control.running && control.visible && !Theme.reducedMotion
        }

        Repeater {
            model: 8
            delegate: Rectangle {
                required property int index
                readonly property real angle: index * Math.PI / 4 - Math.PI / 2
                readonly property real reach: (Math.min(ring.width, ring.height) - ring.dot) / 2
                // 0 for the head, 7 for the last dot behind it.
                readonly property int age: (ring.step % 8 - index + 8) % 8
                width: ring.dot
                height: ring.dot
                radius: ring.dot / 2
                x: ring.width / 2 + reach * Math.cos(angle) - ring.dot / 2
                y: ring.height / 2 + reach * Math.sin(angle) - ring.dot / 2
                color: control.enabled ? Theme.colors.accent.primary : Theme.colors.text.disabled
                opacity: 1 - age / 8
            }
        }
    }
}

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ProgressBar of Tuxon.UI.Style (COMPONENTS-P1.md §15). Track of space.xs
// (working value) in border.control, fill accent.primary; disabled:
// border.subtle and text.disabled. Indeterminate: a third of the track moves
// over 10 x motion.normal (working value); with reduced motion a static
// dashed pattern over the whole track, distinct from any determinate value.
T.ProgressBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Internal, not API: the indeterminate animation runs.
    readonly property bool _tuxonAnimating: travelAnimation.running
    // Role set also when a screen reader starts after the control was created.
    Accessible.role: Accessible.ProgressBar

    readonly property color _tuxonFill: control.enabled ? Theme.colors.accent.primary : Theme.colors.text.disabled

    background: Rectangle {
        // Width without a layout: working value (5 x size.standard), as TextField.
        implicitWidth: Theme.foundation.size.standard * 5
        implicitHeight: Theme.foundation.space.xs
        y: (control.height - height) / 2
        height: Theme.foundation.space.xs
        radius: height / 2
        color: control.enabled ? Theme.colors.border.control : Theme.colors.border.subtle
    }

    contentItem: Item {
        implicitWidth: Theme.foundation.size.standard * 5
        implicitHeight: Theme.foundation.space.xs

        // Determinate.
        Rectangle {
            visible: !control.indeterminate
            width: control.position * parent.width
            height: Theme.foundation.space.xs
            x: control.mirrored ? parent.width - width : 0
            y: (parent.height - height) / 2
            radius: height / 2
            color: control._tuxonFill
        }

        // Indeterminate, moving.
        Item {
            id: moving
            visible: control.indeterminate && !Theme.reducedMotion
            anchors.fill: parent
            clip: true

            Rectangle {
                id: segment
                property real travel
                width: moving.width / 3
                height: Theme.foundation.space.xs
                y: (moving.height - height) / 2
                x: control.mirrored ? moving.width - segment.travel : segment.travel - width
                radius: height / 2
                color: control._tuxonFill

                NumberAnimation on travel {
                    id: travelAnimation
                    from: 0
                    to: moving.width + segment.width
                    duration: 10 * Theme.foundation.motion.normal
                    loops: Animation.Infinite
                    running: moving.visible && control.visible
                }
            }
        }

        // Indeterminate with reduced motion: static dashes.
        Item {
            visible: control.indeterminate && Theme.reducedMotion
            anchors.fill: parent
            clip: true

            Row {
                y: (parent.height - Theme.foundation.space.xs) / 2
                x: control.mirrored ? parent.width - width : 0
                spacing: Theme.foundation.space.sm
                layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

                Repeater {
                    model: Math.ceil(control.availableWidth / (Theme.foundation.space.md + Theme.foundation.space.sm))
                    delegate: Rectangle {
                        width: Theme.foundation.space.md
                        height: Theme.foundation.space.xs
                        radius: height / 2
                        color: control._tuxonFill
                    }
                }
            }
        }
    }
}

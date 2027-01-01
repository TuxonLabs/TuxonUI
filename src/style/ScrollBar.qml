// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ScrollBar of Tuxon.UI.Style (CONTROLS-P0.md §7). With the "as needed"
// policy the handle stays visible while the content does not fit, so
// keyboard scrolling is visible too.
T.ScrollBar {
    id: control

    readonly property bool _tuxonVertical: control.orientation === Qt.Vertical
    readonly property bool _tuxonEngaged: control.enabled && control.interactive && (control.hovered || control.pressed)
    readonly property bool _tuxonShown: control.size < 1.0
        && (control.policy === T.ScrollBar.AlwaysOn || control.policy === T.ScrollBar.AsNeeded)

    hoverEnabled: true
    minimumSize: control._tuxonVertical
                 ? (control.height > 0 ? Theme.foundation.size.compact / control.height : 0)
                 : (control.width > 0 ? Theme.foundation.size.compact / control.width : 0)
    visible: control.policy !== T.ScrollBar.AlwaysOff && (control._tuxonShown || control.policy === T.ScrollBar.AlwaysOn)

    implicitWidth: control._tuxonVertical ? Theme.foundation.space.lg : Theme.foundation.size.standard
    implicitHeight: control._tuxonVertical ? Theme.foundation.size.standard : Theme.foundation.space.lg

    contentItem: Item {
        Rectangle {
            id: handle
            readonly property real thickness: control._tuxonEngaged ? Theme.foundation.space.sm : Theme.foundation.space.xs
            width: control._tuxonVertical ? thickness : parent.width
            height: control._tuxonVertical ? parent.height : thickness
            x: control._tuxonVertical ? (parent.width - width) / 2 : 0
            y: control._tuxonVertical ? 0 : (parent.height - height) / 2
            radius: thickness / 2
            visible: control._tuxonShown
            color: control.enabled ? Theme.colors.text.tertiary : Theme.colors.text.disabled

            // Engaged handle colour on a layer; only its opacity is animated
            // (hover contract in ButtonBackground.qml), pressing is immediate.
            Rectangle {
                anchors.fill: parent
                radius: handle.radius
                color: Theme.colors.text.secondary
                opacity: control._tuxonEngaged ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    id: handleFade
                    enabled: !Theme.reducedMotion && !control.pressed
                    NumberAnimation {
                        duration: handleFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                    }
                }
            }
        }
    }

    background: Rectangle {
        radius: Math.min(width, height) / 2
        visible: control._tuxonShown && opacity > 0
        opacity: control._tuxonEngaged ? 1 : 0
        color: Theme.colors.surface.inset

        Behavior on opacity {
            id: trackFade
            enabled: !Theme.reducedMotion && !control.pressed
            NumberAnimation {
                duration: trackFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
            }
        }
    }
}

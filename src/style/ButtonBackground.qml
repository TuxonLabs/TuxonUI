// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
import QtQuick
import Tuxon.UI

// Internal (not API): background of buttons and the keyboard focus ring.
//
// Interaction contract: the hover layer fades in over motion.fast when the
// pointer enters, stays while the pointer is over the control, and fades out
// over motion.normal when it leaves. The pressed layer appears and disappears
// at once; after a release over the control the hover layer is already shown.
// Reduced motion: no fades. Colours from ButtonColors, bound by the control.
Item {
    id: root

    property bool hasFill: false
    property color fillColor
    property bool hasBorder: false
    property color borderColor
    property color hoverFillColor
    property color hoverBorderColor
    property bool hoverActive: false
    property color pressedFillColor
    property color pressedBorderColor
    property bool pressedActive: false
    property bool focusRing: false
    readonly property alias fill: fill

    Item {
        id: layers
        anchors.fill: parent

        // Rest state. A flat button at rest draws neither fill nor border.
        Rectangle {
            id: fill
            anchors.fill: parent
            radius: Theme.foundation.radius.item
            visible: root.hasFill
            color: root.fillColor
            border.width: root.hasBorder ? Theme.foundation.border.width : 0
            border.color: root.borderColor
        }

        // Hover: only its opacity is animated, so it starts from what is on
        // screen (also on a flat button over a tinted background).
        Rectangle {
            id: hoverLayer
            anchors.fill: parent
            radius: fill.radius
            color: root.hoverFillColor
            border.width: root.hasBorder ? Theme.foundation.border.width : 0
            border.color: root.hoverBorderColor
            opacity: root.hoverActive ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                id: hoverFade
                enabled: !Theme.reducedMotion
                NumberAnimation {
                    duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                }
            }
        }

        // Pressed: immediate.
        Rectangle {
            anchors.fill: parent
            radius: fill.radius
            visible: root.pressedActive
            color: root.pressedFillColor
            border.width: root.hasBorder ? Theme.foundation.border.width : 0
            border.color: root.pressedBorderColor
        }
    }

    FocusIndicator {
        targetRadius: fill.radius
        active: root.focusRing
    }
}

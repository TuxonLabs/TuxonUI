// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ItemDelegate of Tuxon.UI.Style (CONTROLS-P0.md §8). "highlighted" (current
// item) and "checked" mark the row as selected: background state.selected and
// an accent bar, not the background alone (R-08).
T.ItemDelegate {
    id: control

    StyleMetrics { id: metrics }

    readonly property bool _tuxonSelected: control.highlighted || control.checked
    // Internal, not API: the row is the keyboard or pointer target of a list
    // that moves a highlight (ComboBox, Menu): shown by the hover layer.
    property bool _tuxonHot: false
    // Internal, not API: the row is the keyboard target of a container that
    // holds the focus itself (NavigationSidebar): shows the focus ring.
    property bool _tuxonFocusRing: false

    // Accessible name from the text also when a screen reader starts after
    // the control was created (Templates set it only while accessibility is active).
    Accessible.name: control.text
    font: Typography.body.font
    hoverEnabled: true
    padding: Theme.foundation.space.sm
    leftPadding: Theme.foundation.space.xs + Theme.foundation.space.md
    rightPadding: Theme.foundation.space.xs + Theme.foundation.space.md
    spacing: Theme.foundation.space.sm
    icon.width: Theme.foundation.size.icon
    icon.height: Theme.foundation.size.icon

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(Theme.foundation.size.standard,
                            Math.ceil(implicitContentHeight + topPadding + bottomPadding))

    contentItem: IconLabel {
        id: content
        readonly property color foreground: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled
        text: control.text
        font: control.font
        color: foreground
        iconColor: control.icon.color.a > 0 ? control.icon.color : foreground
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        mirrored: control.mirrored
        alignment: Qt.AlignLeft
    }

    background: Item {
        implicitHeight: Theme.foundation.size.standard

        // Rest state: a selected row. Hover and pressed are layers above it
        // (contract in ButtonBackground.qml): hover fades in over motion.fast
        // and out over motion.normal, pressed is immediate.
        Rectangle {
            id: row
            x: Theme.foundation.space.xs
            width: parent.width - 2 * Theme.foundation.space.xs
            height: parent.height
            radius: Theme.foundation.radius.item
            visible: control._tuxonSelected
            color: control.enabled ? Theme.colors.state.selected : Theme.colors.state.disabled
        }
        Rectangle {
            x: row.x
            width: row.width
            height: row.height
            radius: row.radius
            color: Theme.colors.state.hover
            opacity: control.enabled && (control.hovered || control._tuxonHot) ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                id: hoverFade
                enabled: !Theme.reducedMotion
                NumberAnimation {
                    duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                }
            }
        }
        Rectangle {
            x: row.x
            width: row.width
            height: row.height
            radius: row.radius
            visible: control.enabled && control.down
            color: Theme.colors.state.pressed
        }

        // Selection mark at the start edge, above the state layers.
        Rectangle {
            visible: control._tuxonSelected
            width: Theme.foundation.space.xs
            height: Math.min(row.height, metrics.lineHeightFor(control.font.pixelSize))
            radius: width / 2
            x: row.x + (control.mirrored ? row.width - width : 0)
            y: (row.height - height) / 2
            color: control.enabled ? Theme.colors.state.indicator : Theme.colors.text.disabled
        }

        // Focus ring inside the row: its outer edge is the edge of the row
        // background, so it does not cover neighbouring rows.
        Item {
            id: ringTarget
            readonly property real offset: Theme.foundation.focus.gap + Theme.foundation.focus.width
            x: row.x + offset
            y: offset
            width: row.width - 2 * offset
            height: parent.height - 2 * offset
        }
        FocusIndicator {
            // Drawn on the row fill (selected, hover, pressed): state.indicator
            // keeps 3:1 on those surfaces (Color System 1.2, D-25).
            border.color: Theme.colors.state.indicator
            target: ringTarget
            targetRadius: Math.max(0, row.radius - ringTarget.offset)
            active: control.visualFocus || control._tuxonFocusRing
        }
    }
}

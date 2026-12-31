// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ToolTip of Tuxon.UI.Style (CONTROLS-P0.md §10): surface.overlay, role
// "caption". The text is also the accessible name.
T.ToolTip {
    id: control

    StyleMetrics { id: metrics }

    x: control.parent ? (control.parent.width - implicitWidth) / 2 : 0
    y: -implicitHeight - Theme.foundation.space.xs

    font: Typography.caption.font
    padding: Theme.foundation.space.xs
    leftPadding: Theme.foundation.space.sm
    rightPadding: Theme.foundation.space.sm
    margins: Theme.foundation.space.sm
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent | T.Popup.CloseOnReleaseOutsideParent

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    enter: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.foundation.motion.fast }
    }
    exit: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.foundation.motion.fast }
    }

    contentItem: Text {
        text: control.text
        font: control.font
        color: Theme.colors.text.primary
        wrapMode: Text.Wrap
        lineHeightMode: Text.FixedHeight
        lineHeight: metrics.lineHeightFor(control.font.pixelSize)
    }

    background: Rectangle {
        radius: Theme.foundation.radius.item
        color: Theme.colors.surface.overlay
        border.width: Theme.foundation.border.width
        border.color: Theme.colors.border.default
    }
}

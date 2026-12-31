// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Popup of Tuxon.UI.Style (CONTROLS-P0.md §9): surface.overlay with a border.
// A modal popup blocks input but does not dim the content: the opacity of
// surface.backdrop is not defined yet (TBD-C04).
T.Popup {
    id: control

    font: Typography.body.font
    padding: Theme.foundation.space.md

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

    background: Rectangle {
        radius: Theme.foundation.radius.card
        color: Theme.colors.surface.overlay
        border.width: Theme.foundation.border.width
        border.color: Theme.colors.border.default
    }

    // No dimming layer (TBD-C04); the item only takes the input.
    T.Overlay.modal: Item {}
    T.Overlay.modeless: Item {}
}

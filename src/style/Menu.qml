// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Menu of Tuxon.UI.Style (COMPONENTS-P1.md §8): surface.overlay with
// border.default and radius.card; never dims the content (D-27). Keyboard
// (Templates): arrows, Right and Left open and close a submenu, Enter,
// Escape; the underlined letter activates an item.
T.Menu {
    id: control

    font: Typography.body.font
    padding: Theme.foundation.space.xs
    margins: 0
    overlap: Theme.foundation.space.xs

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    delegate: MenuItem {}

    contentItem: ListView {
        implicitHeight: contentHeight
        model: control.contentModel
        interactive: Window.window ? contentHeight + control.topPadding + control.bottomPadding > Window.window.height : false
        clip: true
        currentIndex: control.currentIndex
        boundsBehavior: Flickable.StopAtBounds
        T.ScrollBar.vertical: ScrollBar {}
    }

    enter: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.foundation.motion.fast }
    }
    exit: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.foundation.motion.fast }
    }

    background: Rectangle {
        // Width without content: working value (5 x size.standard), as TextField.
        implicitWidth: Theme.foundation.size.standard * 5
        implicitHeight: Theme.foundation.size.standard
        radius: Theme.foundation.radius.card
        color: Theme.colors.surface.overlay
        border.width: Theme.foundation.border.width
        border.color: Theme.colors.border.default
    }

    // A menu never dims the content, also when it is modal (D-27).
    T.Overlay.modal: Item {}
    T.Overlay.modeless: Item {}
}

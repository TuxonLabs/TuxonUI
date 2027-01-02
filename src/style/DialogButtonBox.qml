// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// DialogButtonBox of Tuxon.UI.Style (COMPONENTS-P1.md §7): P0 buttons at the
// end of the row. The accept button (AcceptRole, YesRole) is the accent
// button; DestructiveRole gives the destructive button (CONTROLS-P0.md §4).
// The order of the buttons is the platform order of Qt (not changed).
T.DialogButtonBox {
    id: control

    spacing: Theme.foundation.space.sm
    padding: Theme.foundation.space.xl
    topPadding: Theme.foundation.space.md
    alignment: Qt.AlignRight

    // The buttons with padding; the background is an empty Item.
    implicitWidth: leftPadding + implicitContentWidth + rightPadding
    implicitHeight: topPadding + implicitContentHeight + bottomPadding

    delegate: Button {
        highlighted: T.DialogButtonBox.buttonRole === T.DialogButtonBox.AcceptRole
                     || T.DialogButtonBox.buttonRole === T.DialogButtonBox.YesRole
    }

    contentItem: ListView {
        implicitWidth: contentWidth
        // The tallest button (buttons grow with the text scale).
        implicitHeight: {
            let h = 0
            for (let i = 0; i < control.count; ++i) {
                const button = control.itemAt(i)
                if (button)
                    h = Math.max(h, button.implicitHeight)
            }
            return h
        }
        model: control.contentModel
        orientation: ListView.Horizontal
        spacing: Theme.foundation.space.sm
        // The row of buttons does not scroll.
        interactive: false
    }

    background: Item {}
}

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// ScrollView of Tuxon.UI.Style (CONTROLS-P0.md §7): no background of its own;
// the bars lie over the content, the vertical one at the end edge (right, or
// left in right-to-left layouts), the horizontal one at the bottom edge.
T.ScrollView {
    id: control

    implicitWidth: control.contentWidth + control.leftPadding + control.rightPadding
    implicitHeight: control.contentHeight + control.topPadding + control.bottomPadding

    T.ScrollBar.vertical: ScrollBar {
        parent: control
        anchors.top: control.top
        anchors.topMargin: control.topPadding
        anchors.bottom: control.bottom
        anchors.bottomMargin: control.bottomPadding
        // Anchored to the right edge; mirroring moves it to the left edge.
        LayoutMirroring.enabled: control.mirrored
        anchors.right: control.right
    }

    T.ScrollBar.horizontal: ScrollBar {
        parent: control
        anchors.bottom: control.bottom
        anchors.left: control.left
        anchors.leftMargin: control.leftPadding
        anchors.right: control.right
        anchors.rightMargin: control.rightPadding
    }
}

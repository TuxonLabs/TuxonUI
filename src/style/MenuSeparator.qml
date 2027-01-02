// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// MenuSeparator of Tuxon.UI.Style (COMPONENTS-P1.md §8): a line of
// border.width in border.default with space.xs above and below.
T.MenuSeparator {
    id: control

    padding: 0
    topPadding: Theme.foundation.space.xs
    bottomPadding: Theme.foundation.space.xs
    leftPadding: Theme.foundation.space.sm
    rightPadding: Theme.foundation.space.sm

    // Content with padding, at least the background with insets.
    implicitWidth: Math.max(leftPadding + implicitContentWidth + rightPadding,
                            leftInset + implicitBackgroundWidth + rightInset)
    implicitHeight: Math.max(topPadding + implicitContentHeight + bottomPadding,
                             topInset + implicitBackgroundHeight + bottomInset)

    contentItem: Rectangle {
        implicitWidth: Theme.foundation.size.standard
        implicitHeight: Theme.foundation.border.width
        color: Theme.colors.border.default
    }
}

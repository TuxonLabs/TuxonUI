// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
import QtQuick
import Tuxon.UI

Column {
    id: section

    property string title
    default property alias content: body.data

    spacing: Theme.foundation.space.sm
    width: parent ? parent.width : 0

    Text {
        text: section.title
        color: Theme.colors.text.primary
        font: Typography.heading.font
        lineHeight: Typography.heading.lineHeight
        lineHeightMode: Text.FixedHeight
    }
    Separator { width: section.width }
    Column {
        id: body
        width: section.width
        spacing: Theme.foundation.space.sm
    }
}

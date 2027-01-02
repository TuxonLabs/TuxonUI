// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Style

// Section: a titled part of a page without a surface (COMPONENTS-P1.md §10).
// Heading in the "heading" role (level 2), optional description in
// text.secondary, children in a column.
Item {
    id: section

    property string title
    property string description
    readonly property int level: 2
    default property alias content: body.data

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        width: section.width
        spacing: Theme.foundation.space.md

        ColumnLayout {
            spacing: Theme.foundation.space.xs
            Layout.fillWidth: true

            Label {
                text: section.title
                font: Typography.heading.font
                wrapMode: Text.Wrap
                Accessible.role: Accessible.Heading
                Layout.fillWidth: true
            }
            Label {
                visible: section.description.length > 0
                text: section.description
                color: Theme.colors.text.secondary
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }
        ColumnLayout {
            id: body
            spacing: Theme.foundation.space.md
            Layout.fillWidth: true
        }
    }
}

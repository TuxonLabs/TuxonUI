// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// A section of a page on an Opaque surface: heading, description, content.
Surface {
    id: section

    property string title
    property string description
    default property alias content: body.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 2 * Theme.foundation.space.xl

    ColumnLayout {
        id: column
        x: Theme.foundation.space.xl
        y: Theme.foundation.space.xl
        width: section.width - 2 * Theme.foundation.space.xl
        spacing: Theme.foundation.space.md

        Label {
            Layout.fillWidth: true
            text: section.title
            font: Typography.heading.font
            wrapMode: Text.Wrap
            Accessible.role: Accessible.Heading
        }
        Label {
            Layout.fillWidth: true
            visible: section.description.length > 0
            text: section.description
            wrapMode: Text.Wrap
            color: Theme.colors.text.secondary
        }
        ColumnLayout {
            id: body
            Layout.fillWidth: true
            Layout.topMargin: Theme.foundation.space.sm
            spacing: Theme.foundation.space.md
        }
    }
}

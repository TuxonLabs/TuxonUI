// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Style

// Card: a group of content on a surface (COMPONENTS-P1.md §9). Surface in
// the Opaque material (default) or Tinted (material: Effects.Tinted), radius
// radius.card, margins space.lg, spacing space.md; no border in Opaque, depth
// by the surface colour. The optional title has the "heading" role, the
// description text.secondary (text.primary on Tinted, R-06). Children are laid
// out in a column (Layout.fillWidth etc. apply).
Surface {
    id: card

    property string title
    property string description
    default property alias content: body.data

    radius: Theme.foundation.radius.card
    implicitWidth: column.implicitWidth + 2 * Theme.foundation.space.lg
    implicitHeight: column.implicitHeight + 2 * Theme.foundation.space.lg

    ColumnLayout {
        id: column
        x: Theme.foundation.space.lg
        y: Theme.foundation.space.lg
        width: card.width - 2 * Theme.foundation.space.lg
        spacing: Theme.foundation.space.md

        ColumnLayout {
            visible: card.title.length > 0 || card.description.length > 0
            spacing: Theme.foundation.space.xs
            Layout.fillWidth: true

            Label {
                visible: card.title.length > 0
                text: card.title
                font: Typography.heading.font
                wrapMode: Text.Wrap
                Accessible.role: Accessible.Heading
                Layout.fillWidth: true
            }
            Label {
                visible: card.description.length > 0
                text: card.description
                color: card.tinted ? Theme.colors.text.primary : Theme.colors.text.secondary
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

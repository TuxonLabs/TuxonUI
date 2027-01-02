// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// EmptyState: no content to show (COMPONENTS-P1.md §18). A centred column:
// optional theme icon (iconName, size.large, text.secondary), title in the
// "heading" role, description in text.secondary and an optional button. The
// texts wrap within the width of the component.
Item {
    id: state

    property string iconName
    property string title
    property string description
    property string actionText

    signal actionTriggered()

    // Internal, not API: a status glyph instead of the icon (ErrorState).
    property string _tuxonStatus

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        width: state.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.foundation.space.md

        Icon {
            visible: state.iconName.length > 0 && state._tuxonStatus.length === 0
            name: state.iconName
            color: Theme.colors.text.secondary
            Layout.preferredWidth: Theme.foundation.size.large
            Layout.preferredHeight: Theme.foundation.size.large
            Layout.alignment: Qt.AlignHCenter
        }
        StatusGlyph {
            visible: state._tuxonStatus.length > 0
            status: state._tuxonStatus.length > 0 ? state._tuxonStatus : "neutral"
            size: Theme.foundation.size.large
            Layout.alignment: Qt.AlignHCenter
        }
        ColumnLayout {
            spacing: Theme.foundation.space.xs
            Layout.fillWidth: true

            Label {
                visible: state.title.length > 0
                text: state.title
                font: Typography.heading.font
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                Accessible.role: Accessible.Heading
                Layout.fillWidth: true
            }
            Label {
                visible: state.description.length > 0
                text: state.description
                color: Theme.colors.text.secondary
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                Layout.fillWidth: true
            }
        }
        Button {
            visible: state.actionText.length > 0
            text: state.actionText
            Layout.alignment: Qt.AlignHCenter
            onClicked: state.actionTriggered()
        }
    }
}

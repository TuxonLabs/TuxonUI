// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Style

// PageHeader: the header of a page (COMPONENTS-P1.md §10). Title in the
// "title" role (heading level 1), optional subtitle in text.secondary;
// children are actions aligned at the end. The heading level is not reported
// to assistive technology by Qt 6.8 QML (NOT VALIDATED).
Item {
    id: header

    property string title
    property string subtitle
    readonly property int level: 1
    default property alias actions: actionRow.data

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: Theme.foundation.space.md

        ColumnLayout {
            spacing: Theme.foundation.space.xs
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            Label {
                text: header.title
                font: Typography.title.font
                wrapMode: Text.Wrap
                Accessible.role: Accessible.Heading
                Layout.fillWidth: true
            }
            Label {
                visible: header.subtitle.length > 0
                text: header.subtitle
                color: Theme.colors.text.secondary
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }
        RowLayout {
            id: actionRow
            visible: children.length > 0
            spacing: Theme.foundation.space.sm
            Layout.alignment: Qt.AlignVCenter
        }
    }
}

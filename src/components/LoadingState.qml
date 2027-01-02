// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Style

// LoadingState: content is loading (COMPONENTS-P1.md §20). BusyIndicator and
// a text in text.secondary; "running" shows and hides the state. With reduced
// motion the indicator stands still and the text carries the information.
Item {
    id: state

    property string text
    property bool running: true

    visible: state.running
    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    Accessible.role: Accessible.StaticText
    Accessible.name: state.text

    ColumnLayout {
        id: column
        width: state.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.foundation.space.md

        BusyIndicator {
            running: state.running
            Accessible.name: state.text
            Layout.alignment: Qt.AlignHCenter
        }
        Label {
            visible: state.text.length > 0
            text: state.text
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            Accessible.ignored: true
            Layout.fillWidth: true
        }
    }
}

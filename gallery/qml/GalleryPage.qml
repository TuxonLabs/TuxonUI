// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// A Gallery page: an introduction and a column of sections.
ColumnLayout {
    id: page

    property string description
    default property alias sections: body.data

    spacing: Theme.foundation.space.lg

    Label {
        Layout.fillWidth: true
        Layout.leftMargin: Theme.foundation.space.xl
        Layout.rightMargin: Theme.foundation.space.xl
        Layout.topMargin: Theme.foundation.space.lg
        visible: page.description.length > 0
        text: page.description
        wrapMode: Text.Wrap
        color: Theme.colors.text.secondary
    }

    ColumnLayout {
        id: body
        Layout.fillWidth: true
        Layout.leftMargin: Theme.foundation.space.xl
        Layout.rightMargin: Theme.foundation.space.xl
        Layout.bottomMargin: Theme.foundation.space.xl
        spacing: Theme.foundation.space.lg
    }
}

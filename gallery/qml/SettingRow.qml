// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// A setting: label and description on the left, its controls on the right.
// On a narrow window the controls go under the text.
GridLayout {
    id: row

    property string label
    property string description
    default property alias controls: controlRow.data

    // Width of the controls in one line.
    readonly property real controlsWidth: {
        let w = 0
        for (let i = 0; i < controlRow.children.length; ++i)
            w += controlRow.children[i].implicitWidth + (i > 0 ? controlRow.spacing : 0)
        return w
    }

    Layout.fillWidth: true
    // Side by side when the controls leave at least as much room for the text.
    columns: row.width >= 2 * row.controlsWidth + row.columnSpacing ? 2 : 1
    columnSpacing: Theme.foundation.space.lg
    rowSpacing: Theme.foundation.space.sm

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        Label {
            Layout.fillWidth: true
            text: row.label
            wrapMode: Text.Wrap
        }
        Label {
            Layout.fillWidth: true
            visible: row.description.length > 0
            text: row.description
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
        }
    }
    Flow {
        id: controlRow
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        Layout.preferredWidth: Math.min(row.controlsWidth, row.width)
        spacing: Theme.foundation.space.sm
    }
}

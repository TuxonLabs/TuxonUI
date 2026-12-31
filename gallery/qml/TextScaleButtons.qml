// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Tuxon.UI

// Text scale while the Gallery runs (Theme.textScale): 100% to 200%.
Row {
    spacing: Theme.foundation.space.sm
    Repeater {
        model: [1.0, 1.25, 1.5, 2.0]
        delegate: Button {
            required property real modelData
            text: Math.round(modelData * 100) + "%"
            checkable: true
            autoExclusive: true
            checked: Math.abs(Theme.textScale - modelData) < 0.001
            onClicked: Theme.textScale = modelData
            Accessible.name: qsTr("Skala tekstu %1%").arg(Math.round(modelData * 100))
        }
    }
}

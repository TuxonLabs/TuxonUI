// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

// A setting switched on and off with a checkable Button (Switch is a P1
// control and is not part of the style yet).
Button {
    property bool on: false
    signal switched(bool on)
    checkable: true
    checked: on
    text: checked ? qsTr("Włączone") : qsTr("Wyłączone")
    onClicked: switched(checked)
}

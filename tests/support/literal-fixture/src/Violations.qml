// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Deliberate violations for the self-test of tools/check_color_literals.py.
import QtQuick

Rectangle {
    color: "#FFFFFF"
    border.color: "red"
    property color c: Qt.rgba(1, 0, 0, 1)
}

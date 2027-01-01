// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// A short note under a control demo: which states to try and where the
// state → token map is documented.
Label {
    Layout.fillWidth: true
    font: Typography.caption.font
    color: Theme.colors.text.secondary
    wrapMode: Text.Wrap
}

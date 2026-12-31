// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Label of Tuxon.UI.Style (CONTROLS-P0.md §3): role "body", text.primary.
// With another typography role's font (e.g. font: Typography.heading.font)
// the line height follows that role.
T.Label {
    id: control

    StyleMetrics { id: metrics }

    font: Typography.body.font
    color: control.enabled ? Theme.colors.text.primary : Theme.colors.text.disabled
    linkColor: Theme.colors.accent.text
    lineHeightMode: Text.FixedHeight
    lineHeight: metrics.lineHeightFor(control.font.pixelSize)
}

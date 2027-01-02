// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.Style

// NavigationItem: an entry of navigation (COMPONENTS-P1.md §11). The look of
// the P0 ItemDelegate: the current entry has state.selected and the
// state.indicator bar (R-08). Compact: icon only, the text as a tool tip
// (system delay) and always as the accessible name.
ItemDelegate {
    id: item

    property bool current: false
    property bool compact: false

    highlighted: item.current
    display: item.compact && item.icon.name.length > 0 ? T.AbstractButton.IconOnly : T.AbstractButton.TextBesideIcon
    leftPadding: item.compact ? (width - icon.width) / 2 : Theme.foundation.space.xs + Theme.foundation.space.md
    rightPadding: item.compact ? (width - icon.width) / 2 : Theme.foundation.space.xs + Theme.foundation.space.md
    implicitWidth: item.compact
                   ? Theme.foundation.size.standard + 2 * Theme.foundation.space.xs
                   : Math.max(implicitBackgroundWidth + leftInset + rightInset,
                              implicitContentWidth + leftPadding + rightPadding)

    Accessible.role: Accessible.PageTab
    Accessible.name: item.text
    Accessible.selectable: true
    Accessible.selected: item.current
    // Activation by assistive technology (AT-SPI "Press"): the same signal
    // as a pointer click, so the owner's activation logic runs unchanged.
    // Focus is not moved; a disabled entry does nothing.
    Accessible.onPressAction: {
        if (item.enabled)
            item.clicked()
    }

    T.ToolTip.text: item.text
    T.ToolTip.visible: item.compact && item.text.length > 0 && item.hovered
    T.ToolTip.delay: Application.styleHints.mousePressAndHoldInterval
}

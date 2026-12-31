// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI

// Internal helper of Tuxon.UI.Style (not API), instantiated where needed.
// All values come from the Typography Runtime; nothing here is a new value.
QtObject {
    // Line height for a font size: the line height of the typography role
    // with that size, else the body ratio. Keeps a fixed, token-based line
    // height when an application gives a control another role's font.
    function lineHeightFor(pixelSize: int): int {
        if (pixelSize === Typography.body.pixelSize)
            return Typography.body.lineHeight
        if (pixelSize === Typography.caption.pixelSize)
            return Typography.caption.lineHeight
        if (pixelSize === Typography.bodyLarge.pixelSize)
            return Typography.bodyLarge.lineHeight
        if (pixelSize === Typography.heading.pixelSize)
            return Typography.heading.lineHeight
        if (pixelSize === Typography.title.pixelSize)
            return Typography.title.lineHeight
        return Math.round(pixelSize * Typography.body.lineHeight / Typography.body.pixelSize)
    }
}

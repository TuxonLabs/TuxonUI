// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// StatusIndicator: the state of an object, e.g. a service
// (COMPONENTS-P1.md §21). A glyph of space.lg in status.<type>.value
// (Neutral: an empty ring in text.secondary) and a text in text.primary. The
// shape differs by type: circle with a check, diamond with "!", circle with
// a cross, circle with "i", empty ring.
Item {
    id: indicator

    enum Type { Success, Warning, Error, Info, Neutral }

    property int type: StatusIndicator.Neutral
    property string text

    implicitWidth: glyph.width + (label.visible ? Theme.foundation.space.sm + label.implicitWidth : 0)
    implicitHeight: Math.max(glyph.height, label.implicitHeight)

    Accessible.role: Accessible.StaticText
    Accessible.name: indicator.text

    StatusGlyph {
        id: glyph
        size: Theme.foundation.space.lg
        status: indicator.type === StatusIndicator.Success ? "success"
              : indicator.type === StatusIndicator.Warning ? "warning"
              : indicator.type === StatusIndicator.Error ? "error"
              : indicator.type === StatusIndicator.Info ? "info" : "neutral"
        x: indicator.LayoutMirroring.enabled ? indicator.width - width : 0
        anchors.verticalCenter: parent.verticalCenter
    }
    Label {
        id: label
        visible: indicator.text.length > 0
        text: indicator.text
        elide: Text.ElideRight
        width: Math.min(implicitWidth, indicator.width - glyph.width - Theme.foundation.space.sm)
        x: indicator.LayoutMirroring.enabled ? indicator.width - glyph.width - Theme.foundation.space.sm - width
                                             : glyph.width + Theme.foundation.space.sm
        anchors.verticalCenter: parent.verticalCenter
        Accessible.ignored: true
    }
}

// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// SearchField: a P0 TextField with a search glyph at the start and a clear
// button at the end while there is text (COMPONENTS-P1.md §13). Escape
// clears the text (with no text the key goes on, e.g. to close a popup);
// Down emits moveToResults().
TextField {
    id: field

    // Accessible name of the clear button.
    property string clearButtonText: qsTr("Clear")

    signal cleared()
    signal moveToResults()

    function clear() {
        if (field.text.length === 0)
            return
        field.text = ""
        field.cleared()
    }

    // Internal: right-to-left layout (TextField has no "mirrored").
    readonly property bool _tuxonMirrored: field.LayoutMirroring.enabled
    readonly property real _tuxonGlyphSpace: Theme.foundation.size.icon + Theme.foundation.space.sm
    leftPadding: field._tuxonMirrored ? Theme.foundation.space.xs + clearButton.width
                                : Theme.foundation.space.md + field._tuxonGlyphSpace
    rightPadding: field._tuxonMirrored ? Theme.foundation.space.md + field._tuxonGlyphSpace
                                 : Theme.foundation.space.xs + clearButton.width

    Accessible.role: Accessible.EditableText
    Accessible.name: field.placeholderText
    inputMethodHints: Qt.ImhNoPredictiveText

    Keys.onEscapePressed: event => {
        if (field.text.length > 0) {
            field.clear()
            event.accepted = true
        } else {
            event.accepted = false
        }
    }
    Keys.onDownPressed: event => {
        field.moveToResults()
        event.accepted = true
    }

    Glyph {
        kind: "search"
        color: field.enabled ? Theme.colors.text.secondary : Theme.colors.text.disabled
        x: field._tuxonMirrored ? field.width - Theme.foundation.space.md - width : Theme.foundation.space.md
        y: (field.height - height) / 2
    }

    ToolButton {
        id: clearButton
        visible: field.text.length > 0 && !field.readOnly
        enabled: field.enabled
        width: Theme.foundation.size.compact
        height: Theme.foundation.size.compact
        x: field._tuxonMirrored ? Theme.foundation.space.xs : field.width - width - Theme.foundation.space.xs
        y: (field.height - height) / 2
        focusPolicy: Qt.NoFocus
        text: field.clearButtonText
        display: T.AbstractButton.IconOnly
        contentItem: Item {
            Glyph {
                anchors.centerIn: parent
                kind: "cross"
                color: clearButton.enabled ? Theme.colors.text.secondary : Theme.colors.text.disabled
            }
        }
        onClicked: {
            field.clear()
            field.forceActiveFocus(Qt.OtherFocusReason)
        }
    }
}

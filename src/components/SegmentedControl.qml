// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// SegmentedControl: the choice of one of a few options
// (COMPONENTS-P1.md §14). Container surface.inset with a border.control
// border; segments are flat P0 buttons, the selected one as a checked P0
// button (accent.primary, accent.foreground). The model is a list of texts or
// of objects { title, iconName } (a JavaScript array or a ListModel). One Tab stop: Left and Right (mirrored in RTL), Home
// and End change the choice; the focus ring is on the selected segment.
T.Control {
    id: control

    property var model
    property int currentIndex: 0
    readonly property int count: repeater.count

    // The choice was changed by the pointer or the keyboard; currentIndex is
    // already updated.
    signal activated(int index)

    function _tuxonSelect(index: int) {
        const i = Math.max(0, Math.min(repeater.count - 1, index))
        if (i === control.currentIndex)
            return
        control.currentIndex = i
        control.activated(i)
    }

    focusPolicy: Qt.StrongFocus
    padding: Theme.foundation.space.xs
    spacing: Theme.foundation.space.xs
    font: Typography.body.font

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    Accessible.role: Accessible.Grouping

    Keys.onPressed: event => {
        if (repeater.count === 0 || !control.enabled)
            return
        const forward = control.mirrored ? Qt.Key_Left : Qt.Key_Right
        const back = control.mirrored ? Qt.Key_Right : Qt.Key_Left
        if (event.key === forward)
            control._tuxonSelect(control.currentIndex + 1)
        else if (event.key === back)
            control._tuxonSelect(control.currentIndex - 1)
        else if (event.key === Qt.Key_Home)
            control._tuxonSelect(0)
        else if (event.key === Qt.Key_End)
            control._tuxonSelect(repeater.count - 1)
        else
            return
        event.accepted = true
    }

    background: Rectangle {
        radius: Theme.foundation.radius.item
        color: control.enabled ? Theme.colors.surface.inset : Theme.colors.state.disabled
        border.width: Theme.foundation.border.width
        border.color: control.enabled ? Theme.colors.border.control : Theme.colors.border.subtle
    }

    contentItem: Row {
        spacing: control.spacing
        layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            id: repeater
            model: control.model
            delegate: Button {
                id: segment
                required property var model
                required property int index
                text: ModelEntry.text(segment.model, "title")
                icon.name: ModelEntry.text(segment.model, "iconName")
                flat: true
                checkable: false
                checked: segment.index === control.currentIndex
                focusPolicy: Qt.NoFocus
                Accessible.role: Accessible.RadioButton
                Accessible.checkable: true
                Accessible.checked: checked
                onClicked: control._tuxonSelect(segment.index)

                // Disabled: the selected segment keeps the border of a
                // disabled checked P0 button (border.default), as its fill
                // is state.disabled like the container.
                Rectangle {
                    anchors.fill: parent
                    visible: !control.enabled && segment.checked
                    radius: Theme.foundation.radius.item
                    color: "transparent"
                    border.width: Theme.foundation.border.width
                    border.color: Theme.colors.border.default
                }
                FocusIndicator {
                    active: control.visualFocus && segment.checked
                    targetRadius: Theme.foundation.radius.item
                }
            }
        }
    }
}

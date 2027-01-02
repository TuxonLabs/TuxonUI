// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// NavigationSidebar: a vertical list of navigation entries
// (COMPONENTS-P1.md §12) on background.secondary. The model is a list of
// objects { title, iconName } (a JavaScript array or a ListModel with these
// roles). The sidebar is one Tab stop: Up, Down, Home and End move the
// indication (focus ring), Return, Enter and Space activate the indicated
// entry. Long lists scroll.
T.Control {
    id: control

    property var model
    property int currentIndex: -1
    property string title
    property bool compact: false
    // Window width below which the sidebar becomes compact (0: never); the
    // application chooses the threshold.
    property real compactBelowWidth: 0
    readonly property bool effectiveCompact: control.compact
        || (control.compactBelowWidth > 0 && control.Window.width > 0
            && control.Window.width < control.compactBelowWidth)
    readonly property int count: list.count

    // An entry was activated by the pointer or the keyboard; currentIndex
    // is already updated.
    signal activated(int index)

    // Internal: the entry the keyboard points at.
    property int _tuxonIndicated: -1

    function activate(index: int) {
        if (index < 0 || index >= list.count)
            return
        control.currentIndex = index
        control._tuxonIndicated = index
        control.activated(index)
    }
    function _tuxonMove(index: int) {
        const i = Math.max(0, Math.min(list.count - 1, index))
        control._tuxonIndicated = i
        list.positionViewAtIndex(i, ListView.Contain)
    }

    focusPolicy: Qt.StrongFocus
    padding: Theme.foundation.space.sm
    leftPadding: 0
    rightPadding: 0
    font: Typography.body.font

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    Accessible.role: Accessible.PageTabList
    Accessible.name: control.title

    onActiveFocusChanged: {
        if (control.activeFocus && control._tuxonIndicated < 0)
            control._tuxonIndicated = Math.max(0, control.currentIndex)
    }
    Keys.onPressed: event => {
        if (list.count === 0)
            return
        const from = control._tuxonIndicated < 0 ? Math.max(0, control.currentIndex) : control._tuxonIndicated
        switch (event.key) {
        case Qt.Key_Up: control._tuxonMove(from - 1); break
        case Qt.Key_Down: control._tuxonMove(from + 1); break
        case Qt.Key_Home: control._tuxonMove(0); break
        case Qt.Key_End: control._tuxonMove(list.count - 1); break
        case Qt.Key_Return:
        case Qt.Key_Enter:
        case Qt.Key_Space: control.activate(from); break
        default: return
        }
        event.accepted = true
    }

    background: Rectangle {
        color: Theme.colors.background.secondary
    }

    contentItem: Item {
        implicitWidth: Math.max(heading.visible ? heading.implicitWidth + 2 * Theme.foundation.space.md : 0,
                                measure.width)
        implicitHeight: (heading.visible ? heading.implicitHeight + Theme.foundation.space.sm : 0)
                        + list.contentHeight

        Label {
            id: heading
            visible: control.title.length > 0 && !control.effectiveCompact
            x: Theme.foundation.space.md
            width: parent.width - 2 * Theme.foundation.space.md
            text: control.title
            color: Theme.colors.text.secondary
            elide: Text.ElideRight
        }

        // Widest entry: the implicit width of the sidebar. A positioner
        // lays out visible items only, so the measuring column is shown with
        // zero opacity inside a clipped empty item, disabled and hidden
        // from assistive technology.
        Item {
            width: 0
            height: 0
            clip: true
            Column {
                id: measure
                opacity: 0
                enabled: false
                Repeater {
                    model: control.model
                    delegate: NavigationItem {
                        id: probe
                        required property var model
                        text: ModelEntry.text(probe.model, "title")
                        icon.name: ModelEntry.text(probe.model, "iconName")
                        compact: control.effectiveCompact
                        Accessible.ignored: true
                    }
                }
            }
        }

        ListView {
            id: list
            y: heading.visible ? heading.height + Theme.foundation.space.sm : 0
            width: parent.width
            height: parent.height - y
            clip: true
            focus: false
            boundsBehavior: Flickable.StopAtBounds
            spacing: Theme.foundation.space.xs
            model: control.model
            currentIndex: control.currentIndex
            T.ScrollBar.vertical: ScrollBar {}

            delegate: NavigationItem {
                id: entry
                required property var model
                required property int index
                width: ListView.view.width
                text: ModelEntry.text(entry.model, "title")
                icon.name: ModelEntry.text(entry.model, "iconName")
                current: entry.index === control.currentIndex
                compact: control.effectiveCompact
                focusPolicy: Qt.NoFocus
                _tuxonFocusRing: control.visualFocus && entry.index === control._tuxonIndicated
                onClicked: control.activate(entry.index)
            }
        }
    }
}

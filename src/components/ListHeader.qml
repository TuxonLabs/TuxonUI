// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl

// ListHeader: column headers above a ListView used as a table
// (COMPONENTS-P1.md §6). The header shows and requests the sort order; it
// does not sort the data. Rows align their columns with columnX() and
// columnWidth().
//
//   ListHeader {
//       ListHeaderColumn { title: "Nazwa"; sortable: true }
//       ListHeaderColumn { title: "Rozmiar"; preferredWidth: 120; sortable: true }
//       onSortRequested: (column, order) => model.sortBy(column, order)
//   }
Item {
    id: header

    default property list<ListHeaderColumn> columns
    // Sorted column (-1: none) and its order (Qt.AscendingOrder or Qt.DescendingOrder).
    property int sortColumn: -1
    property int sortOrder: Qt.AscendingOrder
    // Sort state announced by assistive technology with the column name.
    property string ascendingText: qsTr("sorted ascending")
    property string descendingText: qsTr("sorted descending")

    // A sortable column was activated: the new column and order. The header
    // has already updated sortColumn and sortOrder.
    signal sortRequested(int column, int order)

    readonly property real _fixedWidth: {
        let sum = 0
        for (let i = 0; i < header.columns.length; ++i)
            sum += header.columns[i].preferredWidth
        return sum
    }
    readonly property int _fillCount: {
        let n = 0
        for (let i = 0; i < header.columns.length; ++i)
            if (header.columns[i].preferredWidth <= 0)
                ++n
        return n
    }

    // Width and x of column i, for the cells of the rows below.
    function columnWidth(i: int): real {
        if (i < 0 || i >= header.columns.length)
            return 0
        const w = header.columns[i].preferredWidth
        return w > 0 ? w : Math.max(0, header.width - header._fixedWidth) / Math.max(1, header._fillCount)
    }
    function columnX(i: int): real {
        let x = 0
        for (let k = 0; k < i; ++k)
            x += header.columnWidth(k)
        return header.mirrored ? header.width - x - header.columnWidth(i) : x
    }
    readonly property bool mirrored: header.LayoutMirroring.enabled

    function activate(i: int) {
        if (i < 0 || i >= header.columns.length || !header.columns[i].sortable)
            return
        header.sortOrder = header.sortColumn === i && header.sortOrder === Qt.AscendingOrder
                           ? Qt.DescendingOrder : Qt.AscendingOrder
        header.sortColumn = i
        header.sortRequested(i, header.sortOrder)
    }

    implicitWidth: Math.max(header._fixedWidth, Theme.foundation.size.standard * 5)
    implicitHeight: Math.max(Theme.foundation.size.compact,
                             Typography.caption.lineHeight + 2 * Theme.foundation.space.xs)

    Repeater {
        model: header.columns
        delegate: T.AbstractButton {
            id: cell
            required property ListHeaderColumn modelData
            required property int index
            readonly property bool sorted: header.sortColumn === cell.index
            // Internal, not API: the column read once (a ListHeaderColumn
            // property looked up through modelData can be shadowed).
            readonly property bool _tuxonSortable: cell.modelData.sortable
            readonly property string _tuxonTitle: cell.modelData.title

            x: header.columnX(cell.index)
            width: header.columnWidth(cell.index)
            height: header.height
            hoverEnabled: cell._tuxonSortable
            focusPolicy: cell._tuxonSortable ? Qt.StrongFocus : Qt.NoFocus
            leftPadding: Theme.foundation.space.md
            rightPadding: Theme.foundation.space.md
            text: cell._tuxonTitle
            font: Typography.caption.font

            Accessible.role: Accessible.ColumnHeader
            Accessible.name: cell._tuxonTitle
            Accessible.description: cell.sorted ? (header.sortOrder === Qt.AscendingOrder
                                                   ? header.ascendingText : header.descendingText) : ""
            onClicked: header.activate(cell.index)
            Keys.onReturnPressed: header.activate(cell.index)
            Keys.onEnterPressed: header.activate(cell.index)

            contentItem: Item {
                Text {
                    id: label
                    width: Math.min(implicitWidth, parent.width - (chevron.visible ? chevron.width + Theme.foundation.space.xs : 0))
                    x: header.mirrored ? parent.width - width : 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: cell.text
                    font: cell.font
                    elide: Text.ElideRight
                    // R-10: on a state surface the caption is text.primary.
                    color: cell.sorted || cell.hovered || cell.down ? Theme.colors.text.primary : Theme.colors.text.secondary
                }
                Glyph {
                    id: chevron
                    visible: cell.sorted
                    size: Theme.foundation.size.icon
                    x: header.mirrored ? label.x - width - Theme.foundation.space.xs : label.x + label.width + Theme.foundation.space.xs
                    anchors.verticalCenter: parent.verticalCenter
                    kind: header.sortOrder === Qt.AscendingOrder ? "chevronUp" : "chevronDown"
                    color: Theme.colors.text.primary
                }
            }

            background: Item {
                Rectangle {
                    id: hoverLayer
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.xs / 2
                    radius: Theme.foundation.radius.item
                    color: cell.down ? Theme.colors.state.pressed : Theme.colors.state.hover
                    opacity: cell._tuxonSortable && (cell.hovered || cell.down) ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity {
                        id: hoverFade
                        enabled: !Theme.reducedMotion
                        NumberAnimation {
                            duration: hoverFade.targetValue > 0 ? Theme.foundation.motion.fast : Theme.foundation.motion.normal
                        }
                    }
                }
                // Focus ring inside the cell, as in list rows.
                Item {
                    id: ringTarget
                    readonly property real offset: Theme.foundation.focus.gap + Theme.foundation.focus.width
                    x: offset
                    y: offset
                    width: parent.width - 2 * offset
                    height: parent.height - 2 * offset
                }
                FocusIndicator {
                    target: ringTarget
                    targetRadius: Math.max(0, Theme.foundation.radius.item - ringTarget.offset)
                    active: cell.visualFocus
                }
            }
        }
    }

    Separator {
        anchors.bottom: parent.bottom
        width: parent.width
    }
}

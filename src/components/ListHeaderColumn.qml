// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQml

// ListHeaderColumn: one column of a ListHeader (COMPONENTS-P1.md §6).
QtObject {
    // Column title, also its accessible name.
    property string title
    // Width in logical pixels; 0 = share the remaining width with the other
    // columns of width 0.
    property real preferredWidth: 0
    // The column can be sorted: its cell is a button.
    property bool sortable: false
}

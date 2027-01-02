// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import Tuxon.UI.Components

// ErrorState: an EmptyState for an error (COMPONENTS-P1.md §19). The error
// glyph in status.error.value (a circle with a cross) instead of the icon;
// title, description and action as in EmptyState. The application provides
// the action (e.g. "Try again").
EmptyState {
    _tuxonStatus: "error"
}

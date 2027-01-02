// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

namespace TuxonUI::Internal {

// Fallback style mechanism (D06, D12): the Qt Quick Controls that
// Tuxon.UI.Style does not implement come from Basic, which reads the
// application palette and font. While the TuxonUI style is active, the
// application palette is built from the colour tokens of the resolved scheme
// and the application font is the "body" role of the Typography Runtime; both
// follow the scheme and the text scale. Installed once; does nothing when
// another Qt Quick Controls style is active.
TUXONUI_INTERNAL_EXPORT void installFallbackPalette();

// True once the mechanism has been installed (for tests).
TUXONUI_INTERNAL_EXPORT bool fallbackPaletteInstalled();

} // namespace TuxonUI::Internal

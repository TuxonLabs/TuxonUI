// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <TuxonUI/effectssource.h>

namespace TuxonUI::Internal {

struct ResolvedEffects
{
    bool transparencyAllowed = false;
    bool blurAllowed = false;
    bool operator==(const ResolvedEffects &) const = default;
};

// Materials available in M55 (ARCHITECTURE §7). Full Glass is not one of them.
enum class Material { Opaque = 0, Tinted = 1 };

// ADAPTIVE-GLASS §6.1: an effect is used only if the user wants it and the
// system guarantees it; an unknown capability counts as missing.
TUXONUI_INTERNAL_EXPORT ResolvedEffects resolveEffects(const EffectsPreferences &preferences,
                                                       const EffectsCapabilities &capabilities);

// Tinted only when it was requested and transparency is allowed; every other
// request, including values that are not a material of M55, gives Opaque.
TUXONUI_INTERNAL_EXPORT Material resolveMaterial(int requested, const ResolvedEffects &effects);

} // namespace TuxonUI::Internal

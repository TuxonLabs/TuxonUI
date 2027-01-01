// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "effectsresolver.h"

namespace TuxonUI::Internal {

ResolvedEffects resolveEffects(const EffectsPreferences &p, const EffectsCapabilities &c)
{
    ResolvedEffects r;
    r.transparencyAllowed = p.effectsEnabled && p.transparencyEnabled && !p.reducedTransparency
        && c.transparency.value_or(false);
    r.blurAllowed = r.transparencyAllowed && p.blurEnabled && c.blur.value_or(false);
    return r;
}

Material resolveMaterial(int requested, const ResolvedEffects &effects)
{
    if (requested == int(Material::Tinted) && effects.transparencyAllowed)
        return Material::Tinted;
    return Material::Opaque;
}

} // namespace TuxonUI::Internal

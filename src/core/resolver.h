// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <TuxonUI/appearancesource.h>

#include <QString>
#include <QStringList>
#include <optional>

namespace TuxonUI::Internal {

// Snapshot of one environment source.
struct SourceSnapshot
{
    std::optional<ColorScheme> preference;
    EnvironmentStatus status = EnvironmentStatus::SourceUnavailable;
    QString detail;
};

struct Resolution
{
    ColorScheme scheme = ColorScheme::Light;
    // explicit, injected, portal, qt or fallback
    QString source;
    EnvironmentStatus status = EnvironmentStatus::SourceUnavailable;
    QStringList diagnostics;

    bool operator==(const Resolution &) const = default;
};

// Pure resolution of ARCHITECTURE §4.2 and Color System §5.9; no global state.
// injected: authoritative source, when one is set. portal and qt: nullopt when
// that source is not configured.
TUXONUI_INTERNAL_EXPORT Resolution resolve(ColorMode mode, const std::optional<SourceSnapshot> &injected,
                                           const std::optional<SourceSnapshot> &portal,
                                           const std::optional<SourceSnapshot> &qt);

TUXONUI_INTERNAL_EXPORT QString schemeName(ColorScheme scheme);

} // namespace TuxonUI::Internal

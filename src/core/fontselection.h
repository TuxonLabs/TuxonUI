// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <QString>
#include <QStringList>

namespace TuxonUI::Internal {

// The fallback family of Typography System §2 (a rule of the system, not a token).
inline constexpr char kFallbackFamily[] = "Noto Sans";

struct FontChoice
{
    QString family;
    // "primary" (type.family), "fallback" (Noto Sans) or "system" (Qt's general font)
    QString status;
    QString diagnostics;
    bool operator==(const FontChoice &) const = default;
};

// Pure selection of Typography System §4. Family names match without regard
// to case and to a "[foundry]" suffix.
TUXONUI_INTERNAL_EXPORT FontChoice chooseFamily(const QStringList &available, const QString &primary,
                                                const QString &fallback, const QString &systemFamily);

// The same selection against the application's font database. It only reads
// the database: no font is added and Fontconfig is not changed.
TUXONUI_INTERNAL_EXPORT FontChoice chooseFamilyFromDatabase(const QString &primary);

} // namespace TuxonUI::Internal

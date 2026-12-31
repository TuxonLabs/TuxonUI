// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <TuxonUI/appearancesource.h>

namespace TuxonUI::Internal {

// QStyleHints::colorScheme() of the running application.
class TUXONUI_INTERNAL_EXPORT StyleHintsSource : public AppearanceSource
{
    Q_OBJECT
public:
    explicit StyleHintsSource(QObject *parent = nullptr);
    std::optional<ColorScheme> preference() const override;
    EnvironmentStatus status() const override;
    QString detail() const override;
};

} // namespace TuxonUI::Internal

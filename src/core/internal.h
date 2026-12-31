// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
// Internal declarations: not part of the public API (ARCHITECTURE §5.2).
// TUXONUI_INTERNAL_EXPORT makes them visible to the library's own tests only.
#pragma once

#include <TuxonUI/global.h>

#include <QLoggingCategory>

#define TUXONUI_INTERNAL_EXPORT TUXONUI_EXPORT

namespace TuxonUI::Internal {
Q_DECLARE_EXPORTED_LOGGING_CATEGORY(lcTheme, TUXONUI_INTERNAL_EXPORT)
Q_DECLARE_EXPORTED_LOGGING_CATEGORY(lcPortal, TUXONUI_INTERNAL_EXPORT)
Q_DECLARE_EXPORTED_LOGGING_CATEGORY(lcTypography, TUXONUI_INTERNAL_EXPORT)
Q_DECLARE_EXPORTED_LOGGING_CATEGORY(lcEffects, TUXONUI_INTERNAL_EXPORT)
} // namespace TuxonUI::Internal

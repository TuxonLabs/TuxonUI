// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <TuxonUI/appearancesource.h>
#include <TuxonUI/effectssource.h>
#include <TuxonUI/global.h>

// Process-wide settings of the TuxonUI runtime. Call these from the GUI
// thread after QGuiApplication exists. The library never writes them to disk.
namespace TuxonUI {

// The application's colour mode; default System. Same as Theme.mode in QML.
TUXONUI_EXPORT void setColorMode(ColorMode mode);
TUXONUI_EXPORT ColorMode colorMode();

// Inject an authoritative appearance source (not owned; nullptr removes it).
TUXONUI_EXPORT void setAppearanceSource(AppearanceSource *source);
// Inject the source of effect preferences and capabilities (not owned).
TUXONUI_EXPORT void setEffectsSource(EffectsSource *source);

// Text size multiplier (Theme.textScale), default 1.0, accepted 0.5 to 4.0.
TUXONUI_EXPORT bool setTextScale(double scale);
// Reduced motion (Theme.reducedMotion), default false.
TUXONUI_EXPORT void setReducedMotion(bool reduced);

// The scheme in use and why (Theme.resolvedScheme, Theme.environmentStatus).
TUXONUI_EXPORT ColorScheme resolvedScheme();
TUXONUI_EXPORT EnvironmentStatus environmentStatus();

} // namespace TuxonUI

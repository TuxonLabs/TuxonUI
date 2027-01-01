// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <TuxonUI/appearancesource.h>
#include <TuxonUI/effectssource.h>
#include <TuxonUI/global.h>

#include <QtCore/QString>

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

// Name of the Qt Quick Controls style of TuxonUI: "Tuxon.UI.Style".
TUXONUI_EXPORT QString styleName();
// Select the TuxonUI style for Qt Quick Controls (QQuickStyle::setStyle).
// Call before the first QML engine loads; Qt ignores a later call. An
// explicit QT_QUICK_CONTROLS_STYLE in the environment is kept, so a user or
// test can still choose another style. Returns true if the TuxonUI style was set.
TUXONUI_EXPORT bool initializeStyle();

// The scheme in use and why (Theme.resolvedScheme, Theme.environmentStatus).
TUXONUI_EXPORT ColorScheme resolvedScheme();
TUXONUI_EXPORT EnvironmentStatus environmentStatus();

} // namespace TuxonUI

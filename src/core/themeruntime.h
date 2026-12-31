// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "effectsresolver.h"
#include "fontselection.h"
#include "internal.h"
#include "resolver.h"

#include <TuxonUI/appearancesource.h>
#include <TuxonUI/effectssource.h>

#include <QObject>
#include <QPointer>
#include <optional>

namespace TuxonUI::Internal {

class PortalSettingsSource;
class StyleHintsSource;

// Process-wide state behind Theme, Typography and Effects. One instance per
// QGuiApplication, created on first use as a child of the application and
// destroyed with it. QML singletons are per-engine views of this object.
class TUXONUI_INTERNAL_EXPORT ThemeRuntime : public QObject
{
    Q_OBJECT
public:
    // nullptr (with a warning) when there is no QGuiApplication.
    static ThemeRuntime *instance();
    static int liveInstances();
    ~ThemeRuntime() override;

    ColorMode mode() const { return m_mode; }
    void setMode(ColorMode mode);
    void setInjectedSource(AppearanceSource *source);
    const Resolution &resolution() const { return m_resolution; }
    PortalSettingsSource *portal() const { return m_portal; }

    double textScale() const { return m_textScale; }
    bool setTextScale(double scale);
    bool reducedMotion() const { return m_reducedMotion; }
    void setReducedMotion(bool reduced);

    void setEffectsSource(EffectsSource *source);
    // Reduced transparency requested by the application itself (Effects.reducedTransparency);
    // combined with the source's preference: either one forces Opaque.
    bool applicationReducedTransparency() const { return m_appReducedTransparency; }
    void setApplicationReducedTransparency(bool reduced);
    EffectsPreferences effectsPreferences() const;
    EffectsCapabilities effectsCapabilities() const;
    const ResolvedEffects &effects() const { return m_effects; }

    const FontChoice &fontChoice();

Q_SIGNALS:
    void modeChanged();
    void schemeChanged();
    void resolutionChanged();
    void textScaleChanged();
    void reducedMotionChanged();
    void effectsChanged();

private:
    explicit ThemeRuntime(QObject *parent);
    void resolveScheme();
    void resolveEffectsNow();

    ColorMode m_mode = ColorMode::System;
    QPointer<AppearanceSource> m_injected;
    PortalSettingsSource *m_portal = nullptr;
    StyleHintsSource *m_qt = nullptr;
    Resolution m_resolution;
    double m_textScale = 1.0;
    bool m_reducedMotion = false;
    QPointer<EffectsSource> m_effectsSource;
    bool m_appReducedTransparency = false;
    ResolvedEffects m_effects;
    std::optional<FontChoice> m_font;
};

} // namespace TuxonUI::Internal

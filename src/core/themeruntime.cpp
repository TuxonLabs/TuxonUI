// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "themeruntime.h"

#include "portalsettingssource.h"
#include "stylehintssource.h"
#include "tuxonui_tokens_gen.h"

#include <QDBusConnection>
#include <QGuiApplication>
#include <atomic>
#include <cmath>

namespace TuxonUI::Internal {

Q_LOGGING_CATEGORY(lcTheme, "tuxon.ui.theme", QtInfoMsg)
Q_LOGGING_CATEGORY(lcPortal, "tuxon.ui.portal", QtInfoMsg)
Q_LOGGING_CATEGORY(lcTypography, "tuxon.ui.typography", QtInfoMsg)
Q_LOGGING_CATEGORY(lcEffects, "tuxon.ui.effects", QtInfoMsg)

namespace {
std::atomic_int s_live{0};
QPointer<ThemeRuntime> s_instance;

std::optional<SourceSnapshot> snapshot(const AppearanceSource *s)
{
    if (!s)
        return std::nullopt;
    return SourceSnapshot{s->preference(), s->status(), s->detail()};
}
} // namespace

ThemeRuntime *ThemeRuntime::instance()
{
    if (!s_instance) {
        auto *app = qobject_cast<QGuiApplication *>(QCoreApplication::instance());
        if (!app) {
            qCWarning(lcTheme) << "TuxonUI needs a QGuiApplication";
            return nullptr;
        }
        s_instance = new ThemeRuntime(app);
    }
    return s_instance;
}

int ThemeRuntime::liveInstances()
{
    return s_live.load();
}

ThemeRuntime::ThemeRuntime(QObject *parent)
    : QObject(parent)
{
    ++s_live;
    m_qt = new StyleHintsSource(this);
    connect(m_qt, &AppearanceSource::changed, this, &ThemeRuntime::resolveScheme);
    m_portal = new PortalSettingsSource(QDBusConnection::sessionBus(), this);
    connect(m_portal, &AppearanceSource::changed, this, &ThemeRuntime::resolveScheme);
    resolveScheme();
    m_portal->start();
    resolveEffectsNow();
}

ThemeRuntime::~ThemeRuntime()
{
    --s_live;
}

void ThemeRuntime::setMode(ColorMode mode)
{
    if (mode == m_mode)
        return;
    m_mode = mode;
    Q_EMIT modeChanged();
    resolveScheme();
}

void ThemeRuntime::setInjectedSource(AppearanceSource *source)
{
    if (m_injected == source)
        return;
    if (m_injected)
        disconnect(m_injected, nullptr, this, nullptr);
    m_injected = source;
    if (source) {
        connect(source, &AppearanceSource::changed, this, &ThemeRuntime::resolveScheme);
        connect(source, &QObject::destroyed, this, &ThemeRuntime::resolveScheme);
    }
    resolveScheme();
}

void ThemeRuntime::resolveScheme()
{
    const Resolution r = resolve(m_mode, snapshot(m_injected.data()), snapshot(m_portal), snapshot(m_qt));
    if (r == m_resolution)
        return;
    const bool schemeChange = r.scheme != m_resolution.scheme;
    m_resolution = r;
    qCInfo(lcTheme).noquote() << "scheme" << schemeName(r.scheme) << "source" << r.source << "status"
                              << statusName(r.status) << "|" << r.diagnostics.join(QStringLiteral("; "));
    if (schemeChange)
        Q_EMIT schemeChanged();
    Q_EMIT resolutionChanged();
}

bool ThemeRuntime::setTextScale(double scale)
{
    if (!std::isfinite(scale) || scale < 0.5 || scale > 4.0) {
        qCWarning(lcTypography) << "textScale" << scale << "ignored; accepted range is 0.5 to 4.0";
        return false;
    }
    if (scale != m_textScale) {
        m_textScale = scale;
        Q_EMIT textScaleChanged();
    }
    return true;
}

void ThemeRuntime::setReducedMotion(bool reduced)
{
    if (reduced == m_reducedMotion)
        return;
    m_reducedMotion = reduced;
    Q_EMIT reducedMotionChanged();
}

void ThemeRuntime::setEffectsSource(EffectsSource *source)
{
    if (m_effectsSource == source)
        return;
    if (m_effectsSource)
        disconnect(m_effectsSource, nullptr, this, nullptr);
    m_effectsSource = source;
    if (source) {
        connect(source, &EffectsSource::changed, this, &ThemeRuntime::resolveEffectsNow);
        connect(source, &QObject::destroyed, this, &ThemeRuntime::resolveEffectsNow);
    }
    resolveEffectsNow();
}

void ThemeRuntime::setApplicationReducedTransparency(bool reduced)
{
    if (reduced == m_appReducedTransparency)
        return;
    m_appReducedTransparency = reduced;
    resolveEffectsNow();
    Q_EMIT effectsChanged(); // the input itself changed even if the result did not
}

EffectsPreferences ThemeRuntime::effectsPreferences() const
{
    EffectsPreferences p = m_effectsSource ? m_effectsSource->preferences() : EffectsPreferences{};
    p.reducedTransparency = p.reducedTransparency || m_appReducedTransparency;
    return p;
}

EffectsCapabilities ThemeRuntime::effectsCapabilities() const
{
    return m_effectsSource ? m_effectsSource->capabilities() : EffectsCapabilities{};
}

void ThemeRuntime::resolveEffectsNow()
{
    const ResolvedEffects e = resolveEffects(effectsPreferences(), effectsCapabilities());
    if (e == m_effects)
        return;
    m_effects = e;
    qCInfo(lcEffects) << "transparencyAllowed" << e.transparencyAllowed << "blurAllowed" << e.blurAllowed;
    Q_EMIT effectsChanged();
}

const FontChoice &ThemeRuntime::fontChoice()
{
    if (!m_font) {
        QString primary;
        for (const auto &entry : Tokens::kFoundationTable)
            if (qstrcmp(entry.path, "type.family") == 0)
                primary = QString::fromUtf8(entry.text);
        m_font = chooseFamilyFromDatabase(primary);
        qCInfo(lcTypography).noquote() << "family" << m_font->family << "status" << m_font->status << "|"
                                       << m_font->diagnostics;
    }
    return *m_font;
}

} // namespace TuxonUI::Internal

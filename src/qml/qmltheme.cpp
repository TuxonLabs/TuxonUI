// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "qmltheme.h"

#include "fallbackpalette.h"
#include "themeruntime.h"

#include <TuxonUI/version.h>

#include <atomic>

namespace TuxonUI::Internal {

namespace {
std::atomic_int s_live{0};
}

QmlTheme::QmlTheme(QObject *parent)
    : QObject(parent)
    , m_colors(new Tokens::Colors(&m_dark, this))
    , m_foundation(new Tokens::Foundation(this))
{
    ++s_live;
    if (auto *rt = ThemeRuntime::instance()) {
        connect(rt, &ThemeRuntime::modeChanged, this, &QmlTheme::modeChanged);
        connect(rt, &ThemeRuntime::schemeChanged, this, &QmlTheme::syncScheme);
        connect(rt, &ThemeRuntime::resolutionChanged, this, &QmlTheme::resolutionChanged);
        connect(rt, &ThemeRuntime::textScaleChanged, this, &QmlTheme::textScaleChanged);
        connect(rt, &ThemeRuntime::reducedMotionChanged, this, &QmlTheme::reducedMotionChanged);
        m_dark = rt->resolution().scheme == ColorScheme::Dark;
    }
    // The style may also be chosen by QT_QUICK_CONTROLS_STYLE, without
    // initializeStyle(): the first use of Theme installs the fallback palette.
    installFallbackPalette();
}

QmlTheme::~QmlTheme()
{
    --s_live;
}

int QmlTheme::liveInstances()
{
    return s_live.load();
}

void QmlTheme::syncScheme()
{
    auto *rt = ThemeRuntime::instance();
    const bool dark = rt && rt->resolution().scheme == ColorScheme::Dark;
    if (dark == m_dark)
        return;
    m_dark = dark;
    m_colors->notifyAll(); // every colour binding is re-evaluated
    Q_EMIT resolvedSchemeChanged();
}

QmlTheme::Mode QmlTheme::mode() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? Mode(int(rt->mode())) : Mode::System;
}

void QmlTheme::setMode(Mode mode)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setMode(ColorMode(int(mode)));
}

QString QmlTheme::environmentStatus() const
{
    auto *rt = ThemeRuntime::instance();
    return statusName(rt ? rt->resolution().status : EnvironmentStatus::SourceUnavailable);
}

QString QmlTheme::source() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->resolution().source : QStringLiteral("fallback");
}

QStringList QmlTheme::diagnostics() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->resolution().diagnostics : QStringList{};
}

double QmlTheme::textScale() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->textScale() : 1.0;
}

void QmlTheme::setTextScale(double scale)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setTextScale(scale);
}

bool QmlTheme::reducedMotion() const
{
    auto *rt = ThemeRuntime::instance();
    return rt && rt->reducedMotion();
}

void QmlTheme::setReducedMotion(bool reduced)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setReducedMotion(reduced);
}

QString QmlTheme::tokensVersion() const { return colorTokensVersion(); }
QString QmlTheme::foundationTokensVersion() const { return TuxonUI::foundationTokensVersion(); }
QString QmlTheme::libraryVersion() const { return TuxonUI::libraryVersion(); }

} // namespace TuxonUI::Internal

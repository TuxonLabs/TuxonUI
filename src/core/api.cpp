// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
// Public C++ API (include/TuxonUI/).
#include "fallbackpalette.h"
#include "themeruntime.h"
#include "tuxonui_tokens_gen.h"

#include <TuxonUI/appearancesource.h>
#include <TuxonUI/effectssource.h>
#include <TuxonUI/runtime.h>
#include <TuxonUI/version.h>

#include <QtQuickControls2/QQuickStyle>

namespace TuxonUI {

using Internal::ThemeRuntime;

AppearanceSource::AppearanceSource(QObject *parent) : QObject(parent) {}
AppearanceSource::~AppearanceSource() = default;
QString AppearanceSource::detail() const { return {}; }

EffectsSource::EffectsSource(QObject *parent) : QObject(parent) {}
EffectsSource::~EffectsSource() = default;

QString statusName(EnvironmentStatus status)
{
    switch (status) {
    case EnvironmentStatus::Ok:
        return QStringLiteral("ok");
    case EnvironmentStatus::NoPreference:
        return QStringLiteral("no-preference");
    case EnvironmentStatus::SourceUnavailable:
        return QStringLiteral("source-unavailable");
    case EnvironmentStatus::ReadError:
        return QStringLiteral("read-error");
    case EnvironmentStatus::UnknownValue:
        break;
    }
    return QStringLiteral("unknown-value");
}

QString libraryVersion() { return QStringLiteral(TUXONUI_VERSION_STRING); }
QString colorTokensVersion() { return QString::fromLatin1(Tokens::kColorTokensVersion); }
QString foundationTokensVersion() { return QString::fromLatin1(Tokens::kFoundationTokensVersion); }

void setColorMode(ColorMode mode)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setMode(mode);
}

ColorMode colorMode()
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->mode() : ColorMode::System;
}

void setAppearanceSource(AppearanceSource *source)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setInjectedSource(source);
}

void setEffectsSource(EffectsSource *source)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setEffectsSource(source);
}

bool setTextScale(double scale)
{
    auto *rt = ThemeRuntime::instance();
    return rt && rt->setTextScale(scale);
}

void setReducedMotion(bool reduced)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setReducedMotion(reduced);
}

QString styleName() { return QStringLiteral("Tuxon.UI.Style"); }

bool initializeStyle()
{
    if (qEnvironmentVariableIsSet("QT_QUICK_CONTROLS_STYLE"))
        return false;
    QQuickStyle::setStyle(styleName());
    Internal::installFallbackPalette();
    return true;
}

ColorScheme resolvedScheme()
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->resolution().scheme : ColorScheme::Light;
}

EnvironmentStatus environmentStatus()
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->resolution().status : EnvironmentStatus::SourceUnavailable;
}

} // namespace TuxonUI

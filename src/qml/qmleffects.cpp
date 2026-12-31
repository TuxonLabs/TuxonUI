// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "qmleffects.h"

#include "themeruntime.h"

namespace TuxonUI::Internal {

QmlEffects::QmlEffects(QObject *parent)
    : QObject(parent)
{
    if (auto *rt = ThemeRuntime::instance())
        connect(rt, &ThemeRuntime::effectsChanged, this, &QmlEffects::changed);
}

bool QmlEffects::transparencyAllowed() const
{
    auto *rt = ThemeRuntime::instance();
    return rt && rt->effects().transparencyAllowed;
}

bool QmlEffects::blurAllowed() const
{
    auto *rt = ThemeRuntime::instance();
    return rt && rt->effects().blurAllowed;
}

bool QmlEffects::reducedTransparency() const
{
    auto *rt = ThemeRuntime::instance();
    return rt && rt->effectsPreferences().reducedTransparency;
}

void QmlEffects::setReducedTransparency(bool reduced)
{
    if (auto *rt = ThemeRuntime::instance())
        rt->setApplicationReducedTransparency(reduced);
}

QString QmlEffects::diagnostics() const
{
    auto *rt = ThemeRuntime::instance();
    if (!rt)
        return {};
    const auto p = rt->effectsPreferences();
    const auto c = rt->effectsCapabilities();
    auto cap = [](const std::optional<bool> &v) {
        return v ? (*v ? QStringLiteral("yes") : QStringLiteral("no")) : QStringLiteral("unknown");
    };
    return QStringLiteral("effects=%1 transparency=%2 blur=%3 reducedTransparency=%4; capability transparency=%5 blur=%6")
        .arg(p.effectsEnabled).arg(p.transparencyEnabled).arg(p.blurEnabled).arg(p.reducedTransparency)
        .arg(cap(c.transparency), cap(c.blur));
}

int QmlEffects::resolveMaterial(int requested) const
{
    auto *rt = ThemeRuntime::instance();
    return int(Internal::resolveMaterial(requested, rt ? rt->effects() : ResolvedEffects{}));
}

} // namespace TuxonUI::Internal

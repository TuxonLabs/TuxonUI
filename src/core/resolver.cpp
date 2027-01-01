// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "resolver.h"

namespace TuxonUI::Internal {

QString schemeName(ColorScheme scheme)
{
    return scheme == ColorScheme::Dark ? QStringLiteral("dark") : QStringLiteral("light");
}

namespace {

QString describe(const QString &name, const SourceSnapshot &s)
{
    QString text = QStringLiteral("%1: %2").arg(name, statusName(s.status));
    if (s.preference)
        text += QStringLiteral(" (%1)").arg(schemeName(*s.preference));
    if (!s.detail.isEmpty())
        text += QStringLiteral(" [%1]").arg(s.detail);
    return text;
}

// A source with a value is always Ok; without one it can never be Ok.
EnvironmentStatus normalized(const SourceSnapshot &s)
{
    if (s.preference)
        return EnvironmentStatus::Ok;
    return s.status == EnvironmentStatus::Ok ? EnvironmentStatus::NoPreference : s.status;
}

// The environment part of the hierarchy (steps 2 to 5).
Resolution environment(const std::optional<SourceSnapshot> &injected, const std::optional<SourceSnapshot> &portal,
                       const std::optional<SourceSnapshot> &qt)
{
    Resolution r;
    if (injected) {
        r.diagnostics << describe(QStringLiteral("injected"), *injected);
        r.status = normalized(*injected);
        if (injected->preference) {
            r.scheme = *injected->preference;
            r.source = QStringLiteral("injected");
        } else {
            r.source = QStringLiteral("fallback");
            r.diagnostics << QStringLiteral("injected source has no preference: Light; portal and Qt not consulted");
        }
        return r;
    }
    if (portal)
        r.diagnostics << describe(QStringLiteral("portal"), *portal);
    else
        r.diagnostics << QStringLiteral("portal: not configured");
    if (qt)
        r.diagnostics << describe(QStringLiteral("qt"), *qt);

    if (portal && portal->preference) {
        r.scheme = *portal->preference;
        r.source = QStringLiteral("portal");
        r.status = EnvironmentStatus::Ok;
        if (qt && qt->preference && *qt->preference != *portal->preference)
            r.diagnostics << QStringLiteral("conflict: portal=%1 qt=%2, portal used")
                                 .arg(schemeName(*portal->preference), schemeName(*qt->preference));
    } else if (qt && qt->preference) {
        r.scheme = *qt->preference;
        r.source = QStringLiteral("qt");
        r.status = EnvironmentStatus::Ok;
    } else {
        r.source = QStringLiteral("fallback");
        r.status = portal ? normalized(*portal) : EnvironmentStatus::SourceUnavailable;
        r.diagnostics << QStringLiteral("no environment preference: Light");
    }
    return r;
}

} // namespace

Resolution resolve(ColorMode mode, const std::optional<SourceSnapshot> &injected,
                   const std::optional<SourceSnapshot> &portal, const std::optional<SourceSnapshot> &qt)
{
    Resolution r = environment(injected, portal, qt);
    if (mode != ColorMode::System) {
        // The explicit choice wins; the environment state stays for diagnostics.
        r.scheme = mode == ColorMode::Dark ? ColorScheme::Dark : ColorScheme::Light;
        r.source = QStringLiteral("explicit");
        r.diagnostics.prepend(QStringLiteral("explicit mode %1").arg(schemeName(r.scheme)));
    }
    return r;
}

} // namespace TuxonUI::Internal

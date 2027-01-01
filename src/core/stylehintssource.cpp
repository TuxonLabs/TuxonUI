// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "stylehintssource.h"

#include <QGuiApplication>
#include <QStyleHints>

namespace TuxonUI::Internal {

StyleHintsSource::StyleHintsSource(QObject *parent)
    : AppearanceSource(parent)
{
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &AppearanceSource::changed);
}

std::optional<ColorScheme> StyleHintsSource::preference() const
{
    switch (QGuiApplication::styleHints()->colorScheme()) {
    case Qt::ColorScheme::Dark:
        return ColorScheme::Dark;
    case Qt::ColorScheme::Light:
        return ColorScheme::Light;
    default:
        return std::nullopt;
    }
}

EnvironmentStatus StyleHintsSource::status() const
{
    return preference() ? EnvironmentStatus::Ok : EnvironmentStatus::NoPreference;
}

QString StyleHintsSource::detail() const
{
    return QStringLiteral("QStyleHints::colorScheme on %1").arg(QGuiApplication::platformName());
}

} // namespace TuxonUI::Internal

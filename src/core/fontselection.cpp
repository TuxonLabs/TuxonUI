// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "fontselection.h"

#include <QFontDatabase>

namespace TuxonUI::Internal {

namespace {
QString match(const QStringList &available, const QString &wanted)
{
    for (const QString &family : available) {
        QString name = family;
        if (const qsizetype i = name.indexOf(u" ["); i > 0)
            name.truncate(i);
        if (name.compare(wanted, Qt::CaseInsensitive) == 0)
            return family;
    }
    return {};
}
} // namespace

FontChoice chooseFamily(const QStringList &available, const QString &primary, const QString &fallback,
                        const QString &systemFamily)
{
    if (const QString f = match(available, primary); !f.isEmpty())
        return {f, QStringLiteral("primary"), QStringLiteral("%1 installed").arg(primary)};
    if (const QString f = match(available, fallback); !f.isEmpty())
        return {f, QStringLiteral("fallback"), QStringLiteral("%1 not installed; using %2").arg(primary, fallback)};
    return {systemFamily, QStringLiteral("system"),
            QStringLiteral("%1 and %2 not installed; using the Qt system font %3").arg(primary, fallback, systemFamily)};
}

FontChoice chooseFamilyFromDatabase(const QString &primary)
{
    const QString system = QFontDatabase::systemFont(QFontDatabase::GeneralFont).family();
    return chooseFamily(QFontDatabase::families(), primary, QString::fromLatin1(kFallbackFamily), system);
}

} // namespace TuxonUI::Internal

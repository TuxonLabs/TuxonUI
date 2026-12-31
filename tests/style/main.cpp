// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
#include <TuxonUI/runtime.h>

#include <QIcon>
#include <QStandardPaths>
#include <QtQuickTest>

// Selects the TuxonUI style before any QML engine exists, as an application
// does (standard "import QtQuick.Controls" in the tests).
class Setup : public QObject
{
    Q_OBJECT
public Q_SLOTS:
    void applicationAvailable()
    {
        QStringList paths = QIcon::themeSearchPaths();
        for (const QString &dir : QStandardPaths::standardLocations(QStandardPaths::GenericDataLocation))
            paths << dir + QStringLiteral("/icons");
        QIcon::setThemeSearchPaths(paths);
        QIcon::setThemeName(QStringLiteral("Adwaita"));
        if (!TuxonUI::initializeStyle())
            qWarning("QT_QUICK_CONTROLS_STYLE is set; the test expects the TuxonUI style");
    }
};

QUICK_TEST_MAIN_WITH_SETUP(tst_style, Setup)

#include "main.moc"

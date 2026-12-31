// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
#include <QIcon>
#include <QStandardPaths>
#include <QtQuickTest>

// The application, not the library, chooses the icon theme. The offscreen
// platform has no icon search path, so the system icon directories are added.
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
    }
};

QUICK_TEST_MAIN_WITH_SETUP(tst_qml_foundation, Setup)

#include "main.moc"

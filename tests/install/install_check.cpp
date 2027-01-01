// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Uses only the installed public API and imports Tuxon.UI from the private prefix.
#include <TuxonUI/runtime.h>
#include <TuxonUI/version.h>

#include <QColor>
#include <QGuiApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <cstdio>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    std::printf("built against %s, running %s, tokens %s / %s\n", TUXONUI_VERSION_STRING,
                qPrintable(TuxonUI::libraryVersion()), qPrintable(TuxonUI::colorTokensVersion()),
                qPrintable(TuxonUI::foundationTokensVersion()));
    TuxonUI::setColorMode(TuxonUI::ColorMode::Dark);
    QQmlEngine engine;
    QQmlComponent c(&engine);
    c.setData("import QtQuick\nimport Tuxon.UI\nItem { property color border: Theme.colors.border.default;"
              " property bool dark: Theme.resolvedScheme === Theme.Scheme.Dark;"
              " property int md: Theme.foundation.space.md; Surface {} FocusIndicator {} Separator {} Icon {} }",
              QUrl());
    QObject *o = c.create();
    if (!o) {
        std::fprintf(stderr, "%s\n", qPrintable(c.errorString()));
        return 1;
    }
    const bool ok = o->property("dark").toBool() && o->property("md").toInt() == 12
        && o->property("border").value<QColor>().name() == QStringLiteral("#3a506a");
    std::printf("Tuxon.UI imported from %s: %s\n", qPrintable(engine.importPathList().join(u':')), ok ? "PASS" : "FAIL");
    delete o;
    return ok ? 0 : 1;
}

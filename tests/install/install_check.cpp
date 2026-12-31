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
    // Standard QtQuick.Controls import with the TuxonUI style chosen first.
    const bool styled = TuxonUI::initializeStyle();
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

    // Tuxon.UI.Style from the prefix: P0 controls come from the style, the
    // others (CheckBox) from the Basic fallback.
    QQmlComponent controls(&engine);
    controls.setData("import QtQuick\nimport QtQuick.Controls\nColumn {"
                     " property string button: String(b); property color fill: b.background.children[0].color;"
                     " Label {} Button { id: b; text: 'OK' } ToolButton {} TextField {} ScrollView {}"
                     " ItemDelegate {} CheckBox { id: fallback } property bool basic: fallback.indicator !== null }",
                     QUrl());
    QObject *c2 = controls.create();
    if (!c2) {
        std::fprintf(stderr, "%s\n", qPrintable(controls.errorString()));
        return 1;
    }
    const bool styleOk = styled && c2->property("button").toString().startsWith(u"Button")
        && c2->property("fill").value<QColor>().name() == QStringLiteral("#182a40")
        && c2->property("basic").toBool();
    std::printf("Tuxon.UI.Style controls from the prefix (%s), Basic fallback: %s\n",
                qPrintable(c2->property("button").toString()), styleOk ? "PASS" : "FAIL");
    delete c2;
    return ok && styleOk ? 0 : 1;
}

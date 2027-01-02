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

    // Tuxon.UI.Style from the prefix: P0 and P1 controls come from the style,
    // the others (RadioButton) from the Basic fallback.
    QQmlComponent controls(&engine);
    controls.setData("import QtQuick\nimport QtQuick.Controls\nColumn {"
                     " property string button: String(b); property color fill: b.background.fill.color;"
                     " Label {} Button { id: b; text: 'OK' } ToolButton {} TextField {} ScrollView {}"
                     " ItemDelegate {} CheckBox { id: check } Switch {} Slider {} ComboBox {} ProgressBar {}"
                     " BusyIndicator {} Dialog {} Menu {} RadioButton { id: fallback }"
                     " property string check: String(check);"
                     " property bool basic: fallback.indicator !== null }",
                     QUrl());
    QObject *c2 = controls.create();
    if (!c2) {
        std::fprintf(stderr, "%s\n", qPrintable(controls.errorString()));
        return 1;
    }
    const bool styleOk = styled && c2->property("button").toString().startsWith(u"Button")
        && c2->property("fill").value<QColor>().name() == QStringLiteral("#182a40")
        && c2->property("check").toString().startsWith(u"CheckBox")
        && c2->property("basic").toBool();
    std::printf("Tuxon.UI.Style controls from the prefix (%s), Basic fallback: %s\n",
                qPrintable(c2->property("button").toString()), styleOk ? "PASS" : "FAIL");
    delete c2;
    // Tuxon.UI.Components from the prefix (D07).
    QQmlComponent components(&engine);
    components.setData("import QtQuick\nimport Tuxon.UI.Components\nColumn {"
                       " Card { title: 'Karta' } PageHeader { title: 'Strona' } Section { title: 'Sekcja' }"
                       " NavigationSidebar { id: nav; model: [{ title: 'A', iconName: '' }] }"
                       " NavigationItem { text: 'B' } SearchField {} SegmentedControl { model: ['A', 'B'] }"
                       " ListHeader { ListHeaderColumn { title: 'Nazwa' } }"
                       " InfoBanner { type: InfoBanner.Error; text: 'Błąd' } EmptyState {} ErrorState {}"
                       " LoadingState {} StatusIndicator { type: StatusIndicator.Success }"
                       " property int entries: nav.count }",
                       QUrl());
    QObject *c3 = components.create();
    if (!c3) {
        std::fprintf(stderr, "%s\n", qPrintable(components.errorString()));
        return 1;
    }
    const bool componentsOk = c3->property("entries").toInt() == 1;
    std::printf("Tuxon.UI.Components from the prefix: %s\n", componentsOk ? "PASS" : "FAIL");
    delete c3;
    return ok && styleOk && componentsOk ? 0 : 1;
}

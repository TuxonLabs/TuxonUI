// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// TuxonUI foundation demo (M55.2). Not the Gallery (M55.3).
//
//   tuxonui-foundation-demo [--icon-theme NAME] [--mode system|light|dark]
//                           [--text-scale X] [--tinted-capability]
//                           [--screenshot FILE.png]
#include "demotypes.h"

#include <TuxonUI/runtime.h>
#include <TuxonUI/version.h>

#include <QCommandLineParser>
#include <QGuiApplication>
#include <QIcon>
#include <QMetaProperty>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QTimer>


int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("tuxonui-foundation-demo"));
    QCommandLineParser cli;
    cli.addHelpOption();
    const QCommandLineOption iconTheme(QStringLiteral("icon-theme"), QStringLiteral("Icon theme to use."), QStringLiteral("name"));
    const QCommandLineOption mode(QStringLiteral("mode"), QStringLiteral("system, light or dark."), QStringLiteral("mode"));
    const QCommandLineOption scale(QStringLiteral("text-scale"), QStringLiteral("Text scale."), QStringLiteral("x"));
    const QCommandLineOption tinted(QStringLiteral("tinted-capability"), QStringLiteral("Report a transparency capability."));
    const QCommandLineOption shot(QStringLiteral("screenshot"), QStringLiteral("Save a screenshot and quit."), QStringLiteral("file"));
    cli.addOptions({iconTheme, mode, scale, tinted, shot});
    cli.process(app);

    // The application chooses the icon theme; the library does not.
    if (cli.isSet(iconTheme) || QIcon::themeName().isEmpty()) {
        QStringList paths = QIcon::themeSearchPaths();
        for (const QString &dir : QStandardPaths::standardLocations(QStandardPaths::GenericDataLocation))
            paths << dir + QStringLiteral("/icons");
        QIcon::setThemeSearchPaths(paths);
        QIcon::setThemeName(cli.isSet(iconTheme) ? cli.value(iconTheme) : QStringLiteral("Adwaita"));
    }
    const QString m = cli.value(mode);
    if (m == u"light")
        TuxonUI::setColorMode(TuxonUI::ColorMode::Light);
    else if (m == u"dark")
        TuxonUI::setColorMode(TuxonUI::ColorMode::Dark);
    if (cli.isSet(scale))
        TuxonUI::setTextScale(cli.value(scale).toDouble());

    DemoEffects effects;
    effects.setTransparencyCapable(cli.isSet(tinted));
    DemoEffectsSource effectsSource(&effects);
    TuxonUI::setEffectsSource(&effectsSource);

    QQmlApplicationEngine engine;
    DemoTools tools;
    engine.setInitialProperties({{QStringLiteral("demoEffects"), QVariant::fromValue<QObject *>(&effects)},
                                 {QStringLiteral("demoTools"), QVariant::fromValue<QObject *>(&tools)}});
    engine.loadFromModule("FoundationDemo", "Main");
    if (engine.rootObjects().isEmpty())
        return 1;
    if (cli.isSet(shot)) {
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        QTimer::singleShot(300, &app, [&] {
            const bool ok = window->grabWindow().save(cli.value(shot));
            app.exit(ok ? 0 : 2);
        });
    }
    return app.exec();
}


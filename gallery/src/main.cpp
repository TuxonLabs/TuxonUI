// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// TuxonUI Gallery: demonstration, design and test application of TuxonUI.
//
//   tuxonui-gallery [--mode system|light|dark] [--text-scale X] [--page NAME]
//                   [--tinted-capability] [--reduced-motion] [--icon-theme NAME]
//                   [--screenshot DIR]
//
// The real Qt scale is chosen at start-up (QT_SCALE_FACTOR=1.5 tuxonui-gallery);
// the text scale can also be changed while the Gallery runs. Settings are
// local to the Gallery and are never saved.
#include "galleryeffects.h"
#include "gallerytools.h"

#include <TuxonUI/runtime.h>

#include <QCommandLineParser>
#include <QDir>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QStandardPaths>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("tuxonui-gallery"));
    app.setApplicationDisplayName(QStringLiteral("TuxonUI Gallery"));
    app.setApplicationVersion(QStringLiteral(TUXONUI_GALLERY_VERSION));
    app.setDesktopFileName(QStringLiteral("org.tuxonlabs.TuxonUIGallery"));

    QCommandLineParser cli;
    cli.setApplicationDescription(QStringLiteral("TuxonUI Gallery"));
    cli.addHelpOption();
    cli.addVersionOption();
    const QCommandLineOption mode(QStringLiteral("mode"), QStringLiteral("Colour mode: system, light or dark."), QStringLiteral("mode"));
    const QCommandLineOption scale(QStringLiteral("text-scale"), QStringLiteral("Text scale, e.g. 1.5."), QStringLiteral("x"));
    const QCommandLineOption page(QStringLiteral("page"), QStringLiteral("Page to open: overview, colors, typography, foundations, controls, selection, navigation, status, example, appearance, scaling."), QStringLiteral("name"));
    const QCommandLineOption tinted(QStringLiteral("tinted-capability"), QStringLiteral("Simulate an environment that reports a transparency capability."));
    const QCommandLineOption motion(QStringLiteral("reduced-motion"), QStringLiteral("Start with reduced motion."));
    const QCommandLineOption iconTheme(QStringLiteral("icon-theme"), QStringLiteral("Icon theme to use."), QStringLiteral("name"));
    const QCommandLineOption shot(QStringLiteral("screenshot"), QStringLiteral("Save every page in Light and Dark to DIR and quit (use with QT_QPA_PLATFORM=offscreen for regression images)."), QStringLiteral("dir"));
    cli.addOptions({mode, scale, page, tinted, motion, iconTheme, shot});
    cli.process(app);

    // The application chooses the icon theme; the library does not. Without a
    // theme with symbolic icons (offscreen: none; some sessions: "hicolor")
    // the Gallery uses Adwaita.
    QStringList paths = QIcon::themeSearchPaths();
    for (const QString &dir : QStandardPaths::standardLocations(QStandardPaths::GenericDataLocation))
        paths << dir + QStringLiteral("/icons");
    QIcon::setThemeSearchPaths(paths);
    if (cli.isSet(iconTheme))
        QIcon::setThemeName(cli.value(iconTheme));
    else if (!QIcon::hasThemeIcon(QStringLiteral("go-home-symbolic")))
        QIcon::setThemeName(QStringLiteral("Adwaita"));

    const QString m = cli.value(mode);
    if (m == u"light")
        TuxonUI::setColorMode(TuxonUI::ColorMode::Light);
    else if (m == u"dark")
        TuxonUI::setColorMode(TuxonUI::ColorMode::Dark);
    if (cli.isSet(scale) && !TuxonUI::setTextScale(cli.value(scale).toDouble()))
        qWarning("tuxonui-gallery: text scale %s ignored", qPrintable(cli.value(scale)));
    TuxonUI::setReducedMotion(cli.isSet(motion));

    GalleryEffects effects;
    effects.setTransparencyCapable(cli.isSet(tinted));
    GalleryEffectsSource effectsSource(&effects);
    TuxonUI::setEffectsSource(&effectsSource);

    // Standard "import QtQuick.Controls" in the Gallery QML, TuxonUI style chosen here.
    TuxonUI::initializeStyle();

    QQmlApplicationEngine engine;
#ifdef TUXONUI_GALLERY_QML_IMPORT_DIR
    engine.addImportPath(QStringLiteral(TUXONUI_GALLERY_QML_IMPORT_DIR));
#endif
    GalleryTools tools(QStringLiteral(TUXONUI_GALLERY_VERSION));
    engine.setInitialProperties({
        {QStringLiteral("galleryEffects"), QVariant::fromValue<QObject *>(&effects)},
        {QStringLiteral("tools"), QVariant::fromValue<QObject *>(&tools)},
        {QStringLiteral("startPage"), cli.value(page)},
        {QStringLiteral("screenshotDir"), cli.isSet(shot) ? QDir(cli.value(shot)).absolutePath() : QString()},
    });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("TuxonUIGallery", "Main");
    if (engine.rootObjects().isEmpty())
        return 1;
    return app.exec();
}

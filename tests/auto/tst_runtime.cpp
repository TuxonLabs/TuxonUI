// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Effects (D09), Typography (fonts, weights, Polish characters, text scale,
// HiDPI) and the lifecycle of the runtime and QML singletons.
#include "effectsresolver.h"
#include "fontselection.h"
#include "qmltheme.h"
#include "qmltypography.h"
#include "themeruntime.h"

#include <TuxonUI/runtime.h>

#include <QFontInfo>
#include <QFontMetrics>
#include <QGuiApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickView>
#include <QtTest>

using namespace TuxonUI;
using namespace TuxonUI::Internal;

namespace {
class TestEffects : public EffectsSource
{
public:
    EffectsPreferences p;
    EffectsCapabilities c;
    EffectsPreferences preferences() const override { return p; }
    EffectsCapabilities capabilities() const override { return c; }
    void update() { Q_EMIT changed(); }
};

const QString kPolish = QStringLiteral("Zażółć gęślą jaźń ZAŻÓŁĆ GĘŚLĄ JAŹŃ ąćęłńóśźż ĄĆĘŁŃÓŚŹŻ");

std::unique_ptr<QObject> createQml(QQmlEngine &engine, const QByteArray &body)
{
    QQmlComponent c(&engine);
    c.setData("import QtQuick\nimport Tuxon.UI\n" + body, QUrl());
    std::unique_ptr<QObject> o(c.create());
    if (!o)
        qWarning().noquote() << c.errorString();
    return o;
}
} // namespace

class TstRuntime : public QObject
{
    Q_OBJECT
private Q_SLOTS:
    void init() { QTest::failOnWarning(QRegularExpression(QStringLiteral(".*"))); }

    // ---- Effects -----------------------------------------------------------------
    void effects_rule_data()
    {
        QTest::addColumn<bool>("effects");
        QTest::addColumn<bool>("transparency");
        QTest::addColumn<bool>("reduced");
        QTest::addColumn<int>("capability"); // -1 unknown, 0 no, 1 yes
        QTest::addColumn<bool>("allowed");
        QTest::newRow("all yes") << true << true << false << 1 << true;
        QTest::newRow("capability unknown") << true << true << false << -1 << false;
        QTest::newRow("capability no") << true << true << false << 0 << false;
        QTest::newRow("effects off") << false << true << false << 1 << false;
        QTest::newRow("transparency off") << true << false << false << 1 << false;
        QTest::newRow("reduced transparency") << true << true << true << 1 << false;
    }
    void effects_rule()
    {
        QFETCH(bool, effects);
        QFETCH(bool, transparency);
        QFETCH(bool, reduced);
        QFETCH(int, capability);
        QFETCH(bool, allowed);
        EffectsPreferences p{effects, transparency, true, reduced};
        EffectsCapabilities c;
        if (capability >= 0)
            c.transparency = capability == 1;
        const ResolvedEffects r = resolveEffects(p, c);
        QCOMPARE(r.transparencyAllowed, allowed);
        QCOMPARE(resolveMaterial(int(Material::Tinted), r), allowed ? Material::Tinted : Material::Opaque);
        QCOMPARE(resolveMaterial(int(Material::Opaque), r), Material::Opaque);
        QCOMPARE(resolveMaterial(2, r), Material::Opaque);  // not an M55 material (e.g. Full Glass): never Tinted
        QCOMPARE(resolveMaterial(-1, r), Material::Opaque);
    }
    void effects_blurNeverWithoutCapability()
    {
        EffectsCapabilities c;
        c.transparency = true;
        QVERIFY(!resolveEffects({}, c).blurAllowed);
    }
    void effects_surfaceMaterials()
    {
        QQmlEngine engine;
        auto o = createQml(engine, "Item { property alias s: surf; Surface { id: surf; material: Effects.Tinted } }");
        QVERIFY(o);
        QObject *s = o->property("s").value<QObject *>();
        QmlTheme theme;
        auto colorOf = [](QObject *obj) { return obj->property("color").value<QColor>(); };
        // default: no adapter, capability unknown -> Opaque surface.base
        QCOMPARE(s->property("resolvedMaterial").toInt(), 0);
        QCOMPARE(colorOf(s), theme.colors()->surface_()->base_());
        TestEffects fx;
        fx.c.transparency = true;
        setEffectsSource(&fx);
        QCOMPARE(s->property("resolvedMaterial").toInt(), 1);
        QCOMPARE(colorOf(s), theme.colors()->glass_()->surface_());
        QCOMPARE(colorOf(s).alpha() < 255, true);
        // reduced transparency from the source and from the application
        fx.p.reducedTransparency = true;
        fx.update();
        QCOMPARE(s->property("resolvedMaterial").toInt(), 0);
        fx.p.reducedTransparency = false;
        fx.update();
        QCOMPARE(s->property("resolvedMaterial").toInt(), 1);
        auto *rt = ThemeRuntime::instance();
        rt->setApplicationReducedTransparency(true);
        QCOMPARE(s->property("resolvedMaterial").toInt(), 0);
        QCOMPARE(colorOf(s), theme.colors()->surface_()->base_());
        rt->setApplicationReducedTransparency(false);
        // source removed: capability unknown again
        setEffectsSource(nullptr);
        QCOMPARE(s->property("resolvedMaterial").toInt(), 0);
        QVERIFY(!s->property("tinted").toBool());
    }

    // ---- Typography --------------------------------------------------------------
    void typography_choosePure()
    {
        const QString sys = QStringLiteral("DejaVu Sans");
        QCOMPARE(chooseFamily({"Noto Sans", "Selawik"}, "Selawik", "Noto Sans", sys).status, QStringLiteral("primary"));
        QCOMPARE(chooseFamily({"selawik [MSFT]"}, "Selawik", "Noto Sans", sys).family, QStringLiteral("selawik [MSFT]"));
        const FontChoice f = chooseFamily({"Noto Sans", "DejaVu Sans"}, "Selawik", "Noto Sans", sys);
        QCOMPARE(f.family, QStringLiteral("Noto Sans"));
        QCOMPARE(f.status, QStringLiteral("fallback"));
        QVERIFY(f.diagnostics.contains(u"Selawik not installed"));
        const FontChoice s = chooseFamily({"DejaVu Sans"}, "Selawik", "Noto Sans", sys);
        QCOMPARE(s.family, sys);
        QCOMPARE(s.status, QStringLiteral("system"));
    }
    void typography_environmentFamily()
    {
        // TUXONUI_EXPECT_FAMILY is set by CTest together with a private FONTCONFIG_FILE.
        const QString expected = qEnvironmentVariable("TUXONUI_EXPECT_FAMILY");
        if (expected.isEmpty())
            QSKIP("no font environment configured");
        QmlTypography t;
        qInfo().noquote() << "font choice:" << t.family() << t.familyStatus() << t.diagnostics();
        QCOMPARE(t.familyStatus(), expected);
        if (expected == u"primary")
            QCOMPARE(t.family(), QStringLiteral("Selawik"));
        else if (expected == u"fallback")
            QCOMPARE(t.family(), QStringLiteral("Noto Sans"));
        // the selected family really renders, with Polish characters
        const QFont f = t.body()->font();
        if (expected != u"system") // the system font may be an alias (e.g. "Sans Serif")
            QCOMPARE(QFontInfo(f).family(), t.family());
        const QFontMetrics fm(f);
        for (const QChar ch : kPolish)
            QVERIFY2(ch.isSpace() || fm.inFont(ch), qPrintable(QStringLiteral("missing %1 in %2").arg(ch).arg(t.family())));
    }
    void typography_rolesFromTokens()
    {
        QmlTypography t;
        struct R { TypeRole *role; int size, line, weight; };
        const R roles[] = {{t.caption(), 12, 16, 400}, {t.body(), 14, 20, 400}, {t.bodyLarge(), 18, 24, 400},
                           {t.heading(), 20, 28, 600}, {t.title(), 28, 36, 600}};
        for (const R &r : roles) {
            QCOMPARE(r.role->pixelSize(), r.size);
            QCOMPARE(r.role->lineHeight(), r.line);
            QCOMPARE(r.role->weight(), r.weight);
            QCOMPARE(r.role->font().pixelSize(), r.size);
            QCOMPARE(r.role->font().weight(), QFont::Weight(r.weight));
        }
        QCOMPARE(t.requestedFamily(), QStringLiteral("Selawik"));
    }
    void typography_weightResolution()
    {
        if (qEnvironmentVariable("TUXONUI_EXPECT_FAMILY") != u"primary")
            QSKIP("needs Selawik");
        QmlTypography t;
        const QFontInfo regular(t.body()->font());
        const QFontInfo semibold(t.heading()->font());
        qInfo() << "body" << regular.styleName() << regular.weight() << "heading" << semibold.styleName()
                << semibold.weight();
        QCOMPARE(regular.weight(), 400);
        QCOMPARE(semibold.weight(), 600);
        QCOMPARE(semibold.styleName(), QStringLiteral("Semibold"));
    }
    void typography_textScale_data()
    {
        QTest::addColumn<double>("scale");
        QTest::newRow("1.0") << 1.0;
        QTest::newRow("1.25") << 1.25;
        QTest::newRow("1.5") << 1.5;
        QTest::newRow("2.0") << 2.0;
    }
    void typography_textScale()
    {
        QFETCH(double, scale);
        QmlTypography t;
        QSignalSpy spy(t.body(), &TypeRole::changed);
        QVERIFY(setTextScale(scale));
        QCOMPARE(t.body()->pixelSize(), int(std::lround(14 * scale)));
        QCOMPARE(t.body()->lineHeight(), int(std::lround(20 * scale)));
        QCOMPARE(t.title()->pixelSize(), int(std::lround(28 * scale)));
        QCOMPARE(t.caption()->lineHeight(), int(std::lround(16 * scale)));
        QCOMPARE(spy.count(), scale == 1.0 ? 0 : 1);
        // Polish text in a fixed line height is not clipped
        QQmlEngine engine;
        auto o = createQml(engine, "Text { text: \"" + kPolish.toUtf8() + "\"; font: Typography.body.font;"
                                   " lineHeight: Typography.body.lineHeight; lineHeightMode: Text.FixedHeight }");
        QVERIFY(o);
        auto *text = qobject_cast<QQuickItem *>(o.get());
        const QFontMetrics fm(t.body()->font());
        QCOMPARE(qRound(text->implicitHeight()), t.body()->lineHeight());
        QVERIFY2(fm.ascent() + fm.descent() <= t.body()->lineHeight() + 1,
                 qPrintable(QStringLiteral("ascent+descent %1 > line height %2").arg(fm.ascent() + fm.descent())
                                .arg(t.body()->lineHeight())));
        setTextScale(1.0);
    }
    void typography_textScaleRejected()
    {
        QTest::ignoreMessage(QtWarningMsg, QRegularExpression(QStringLiteral("textScale .* ignored")));
        QVERIFY(!setTextScale(0.0));
        QTest::ignoreMessage(QtWarningMsg, QRegularExpression(QStringLiteral("textScale .* ignored")));
        QVERIFY(!setTextScale(std::numeric_limits<double>::quiet_NaN()));
        QCOMPARE(ThemeRuntime::instance()->textScale(), 1.0);
    }
    void typography_hidpiNotDoubled()
    {
        // QT_SCALE_FACTOR=2 is set by CTest for this test's HiDPI run.
        const qreal dpr = qEnvironmentVariableIntValue("TUXONUI_EXPECT_DPR");
        if (dpr <= 0)
            QSKIP("not the HiDPI run");
        QQuickView view;
        QQmlComponent c(view.engine());
        c.setData("import QtQuick\nimport Tuxon.UI\nText { text: \"Ż\"; font: Typography.body.font;"
                  " lineHeight: Typography.body.lineHeight; lineHeightMode: Text.FixedHeight }", QUrl());
        auto *text = qobject_cast<QQuickItem *>(c.create());
        QVERIFY2(text, qPrintable(c.errorString()));
        text->setParentItem(view.contentItem());
        view.resize(100, 40);
        view.show();
        QVERIFY(QTest::qWaitForWindowExposed(&view));
        QCOMPARE(view.effectiveDevicePixelRatio(), dpr);
        QmlTypography t;
        QCOMPARE(t.body()->pixelSize(), 14); // logical; Qt applies the device ratio once
        QCOMPARE(qRound(text->implicitHeight()), 20);
        const QImage img = view.grabWindow();
        QCOMPARE(img.width(), qRound(view.width() * dpr)); // rendered at device resolution
    }

    // ---- lifecycle ------------------------------------------------------------
    void lifecycle_singletons()
    {
        QCOMPARE(ThemeRuntime::liveInstances(), 1);
        const int before = QmlTheme::liveInstances();
        {
            QQmlEngine a, b;
            auto oa = createQml(a, "Item { property int m: Theme.mode }");
            auto ob = createQml(b, "Item { property color c: Theme.colors.text.primary }");
            QVERIFY(oa && ob);
            QCOMPARE(QmlTheme::liveInstances(), before + 2); // one view per engine
            QSignalSpy spy(ob.get(), SIGNAL(cChanged()));
            setColorMode(ColorMode::Dark);
            QCOMPARE(oa->property("m").toInt(), int(ColorMode::Dark)); // one shared state
            QCOMPARE(spy.count(), 1);
            setColorMode(ColorMode::System);
        }
        QCOMPARE(QmlTheme::liveInstances(), before);
        QCOMPARE(ThemeRuntime::liveInstances(), 1); // lives as long as the application
        QCOMPARE(ThemeRuntime::instance()->parent(), QCoreApplication::instance());
    }
};

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    int rc;
    {
        TstRuntime t;
        rc = QTest::qExec(&t, argc, argv);
    }
    return rc;
}

#include "tst_runtime.moc"

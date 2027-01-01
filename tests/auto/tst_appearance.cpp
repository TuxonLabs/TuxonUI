// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Theme Runtime: portal client (CODE-01), source hierarchy and resolution
// (ARCHITECTURE §4, Color System §5.9), S-05 scenarios. Runs on a PRIVATE bus.
#include "fakeportal.h"
#include "portalsettingssource.h"
#include "resolver.h"
#include "themeruntime.h"

#include <TuxonUI/runtime.h>

#include <QDir>
#include <QDirIterator>
#include <QGuiApplication>
#include <QStyleHints>

using namespace TuxonUI;
using namespace TuxonUI::Internal;

namespace {
class SettableSource : public AppearanceSource
{
public:
    std::optional<ColorScheme> value;
    EnvironmentStatus st = EnvironmentStatus::NoPreference;
    std::optional<ColorScheme> preference() const override { return value; }
    EnvironmentStatus status() const override { return value ? EnvironmentStatus::Ok : st; }
    void set(std::optional<ColorScheme> v, EnvironmentStatus s = EnvironmentStatus::NoPreference)
    {
        value = v;
        st = s;
        Q_EMIT changed();
    }
};

SourceSnapshot snap(std::optional<ColorScheme> p, EnvironmentStatus s = EnvironmentStatus::Ok)
{
    return {p, p ? EnvironmentStatus::Ok : s, {}};
}

// Portal + Qt (modelled) + resolver, as the runtime wires them.
struct Rig
{
    PortalSettingsSource portal{QDBusConnection::sessionBus()};
    SettableSource qt;
    std::optional<SettableSource *> injected;
    ColorMode mode = ColorMode::System;
    Resolution r() const
    {
        std::optional<SourceSnapshot> inj;
        if (injected)
            inj = SourceSnapshot{(*injected)->preference(), (*injected)->status(), {}};
        return resolve(mode, inj, SourceSnapshot{portal.preference(), portal.status(), portal.detail()},
                       SourceSnapshot{qt.preference(), qt.status(), {}});
    }
    Rig() { portal.start(); }
};
} // namespace

class TstAppearance : public QObject
{
    Q_OBJECT
    FakePortal m_portal;

    void startPortal(const QStringList &args) { QVERIFY(m_portal.start(args)); }

private Q_SLOTS:
    void initTestCase()
    {
        requirePrivateBus();
        QVERIFY(!portalRegistered());
    }
    void cleanup() { m_portal.clear(); }

    // ---- pure resolver: Color System §5.9 table --------------------------
    void table59_data()
    {
        QTest::addColumn<int>("mode");
        QTest::addColumn<int>("pref");    // -1 none, 0 light, 1 dark
        QTest::addColumn<int>("status");
        QTest::addColumn<int>("scheme");
        QTest::addColumn<QString>("statusName");
        const int L = int(ColorScheme::Light), D = int(ColorScheme::Dark);
        QTest::newRow("light any") << int(ColorMode::Light) << 1 << 0 << L << "ok";
        QTest::newRow("dark any") << int(ColorMode::Dark) << 0 << 0 << D << "ok";
        QTest::newRow("system prefer dark") << int(ColorMode::System) << 1 << 0 << D << "ok";
        QTest::newRow("system prefer light") << int(ColorMode::System) << 0 << 0 << L << "ok";
        QTest::newRow("system no preference") << int(ColorMode::System) << -1 << int(EnvironmentStatus::NoPreference) << L << "no-preference";
        QTest::newRow("system no source") << int(ColorMode::System) << -1 << int(EnvironmentStatus::SourceUnavailable) << L << "source-unavailable";
        QTest::newRow("system read error") << int(ColorMode::System) << -1 << int(EnvironmentStatus::ReadError) << L << "read-error";
        QTest::newRow("system unknown value") << int(ColorMode::System) << -1 << int(EnvironmentStatus::UnknownValue) << L << "unknown-value";
    }
    void table59()
    {
        QFETCH(int, mode);
        QFETCH(int, pref);
        QFETCH(int, status);
        QFETCH(int, scheme);
        QFETCH(QString, statusName);
        std::optional<ColorScheme> p;
        if (pref >= 0)
            p = ColorScheme(pref);
        const Resolution r = resolve(ColorMode(mode), std::nullopt, snap(p, EnvironmentStatus(status)), std::nullopt);
        QCOMPARE(int(r.scheme), scheme);
        QCOMPARE(TuxonUI::statusName(r.status), statusName);
    }
    void hierarchy()
    {
        const auto dark = snap(ColorScheme::Dark), light = snap(ColorScheme::Light);
        const auto none = snap(std::nullopt, EnvironmentStatus::NoPreference);
        // injected excludes portal and Qt; no value from it gives Light
        QCOMPARE(resolve(ColorMode::System, dark, light, light).source, QStringLiteral("injected"));
        Resolution r = resolve(ColorMode::System, none, dark, dark);
        QCOMPARE(r.scheme, ColorScheme::Light);
        QCOMPARE(r.source, QStringLiteral("fallback"));
        QVERIFY(r.diagnostics.join(u' ').contains(u"portal and Qt not consulted"));
        // portal before Qt, conflict logged
        r = resolve(ColorMode::System, std::nullopt, light, dark);
        QCOMPARE(r.scheme, ColorScheme::Light);
        QCOMPARE(r.source, QStringLiteral("portal"));
        QVERIFY(r.diagnostics.join(u' ').contains(u"conflict: portal=light qt=dark"));
        // Qt when the portal gives nothing
        r = resolve(ColorMode::System, std::nullopt, none, dark);
        QCOMPARE(r.scheme, ColorScheme::Dark);
        QCOMPARE(r.source, QStringLiteral("qt"));
        // nothing at all: Light with diagnostics
        r = resolve(ColorMode::System, std::nullopt, std::nullopt, std::nullopt);
        QCOMPARE(r.scheme, ColorScheme::Light);
        QCOMPARE(r.status, EnvironmentStatus::SourceUnavailable);
        QVERIFY(r.diagnostics.join(u' ').contains(u"Light"));
        // explicit wins over everything, environment stays in diagnostics
        r = resolve(ColorMode::Light, dark, dark, dark);
        QCOMPARE(r.scheme, ColorScheme::Light);
        QCOMPARE(r.source, QStringLiteral("explicit"));
        QVERIFY(r.diagnostics.join(u' ').contains(u"injected: ok (dark)"));
    }

    // ---- S-05 scenarios against the fake portal ------------------------------
    void s05_c01_explicitLight()
    {
        startPortal({"--scheme", "1"});
        Rig g;
        g.qt.set(ColorScheme::Dark);
        g.mode = ColorMode::Light;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::Ok);
        QCOMPARE(g.r().scheme, ColorScheme::Light);
        QCOMPARE(g.r().source, QStringLiteral("explicit"));
    }
    void s05_c02_explicitDark()
    {
        startPortal({"--scheme", "2"});
        Rig g;
        g.mode = ColorMode::Dark;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::Ok);
        QCOMPARE(g.r().scheme, ColorScheme::Dark);
    }
    void s05_c03_c04_system()
    {
        startPortal({"--scheme", "1"});
        Rig g;
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
        QCOMPARE(g.r().scheme, ColorScheme::Dark);
        QCOMPARE(g.r().source, QStringLiteral("portal"));
        QVERIFY(!g.portal.usesReadFallback());
    }
    void s05_c05_noPreference()
    {
        startPortal({"--scheme", "0"});
        Rig g;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::NoPreference);
        QCOMPARE(g.r().scheme, ColorScheme::Light);
        QCOMPARE(g.r().status, EnvironmentStatus::NoPreference);
    }
    void s05_c06_noServiceAndNoActivation()
    {
        Rig g;
        QTRY_VERIFY(g.portal.detail().contains(u"no owner"));
        QCOMPARE(g.portal.status(), EnvironmentStatus::SourceUnavailable);
        QCOMPARE(g.portal.callsSent(), 0); // nothing was sent to the portal name
        QCOMPARE(g.r().scheme, ColorScheme::Light);
        QCOMPARE(g.r().status, EnvironmentStatus::SourceUnavailable);
    }
    void s05_c07_noSettingsInterface()
    {
        startPortal({"--no-settings"});
        Rig g;
        QTRY_VERIFY(g.portal.detail().contains(u"UnknownInterface"));
        QCOMPARE(g.portal.status(), EnvironmentStatus::SourceUnavailable);
        QCOMPARE(g.r().scheme, ColorScheme::Light);
    }
    void s05_c08_invalid_data()
    {
        QTest::addColumn<QStringList>("args");
        QTest::addColumn<QString>("detail");
        QTest::newRow("value 7") << QStringList{"--scheme", "7"} << "unknown value 7";
        QTest::newRow("string type") << QStringList{"--string-value"} << "expected uint32";
        QTest::newRow("nested variant") << QStringList{"--scheme", "1", "--nested"} << "nested variant";
    }
    void s05_c08_invalid()
    {
        QFETCH(QStringList, args);
        QFETCH(QString, detail);
        startPortal(args);
        Rig g;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::UnknownValue);
        QVERIFY2(g.portal.detail().contains(detail), qPrintable(g.portal.detail()));
        QCOMPARE(g.r().scheme, ColorScheme::Light);
        QCOMPARE(g.r().status, EnvironmentStatus::UnknownValue);
    }
    void s05_c09_liveChange()
    {
        startPortal({"--scheme", "2"});
        Rig g;
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Light));
        m_portal.send("set 1");
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
        m_portal.send("set 0");
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::NoPreference);
        m_portal.send("set 9");
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::UnknownValue);
        m_portal.send("set-nested");
        QTRY_VERIFY(g.portal.detail().contains(u"SettingChanged: nested variant"));
    }
    void s05_c10_restartAndLoss()
    {
        startPortal({"--scheme", "1"});
        Rig g;
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
        m_portal.kill();
        QTRY_VERIFY(g.portal.detail().contains(u"owner lost"));
        QCOMPARE(g.r().scheme, ColorScheme::Light);
        QCOMPARE(g.r().status, EnvironmentStatus::SourceUnavailable);
        startPortal({"--scheme", "1"});
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
    }
    void s05_c11_staleReplyRejected()
    {
        startPortal({"--scheme", "2", "--delay-first-ms", "400"});
        Rig g;
        QVERIFY(m_portal.waitFor("DELAYING"));
        m_portal.send("set 1"); // newer information arrives first
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
        QTRY_COMPARE_WITH_TIMEOUT(g.portal.staleRepliesRejected(), 1, 3000);
        QCOMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
    }
    void s05_c12_conflict()
    {
        startPortal({"--scheme", "2"});
        Rig g;
        g.qt.set(ColorScheme::Dark);
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::Ok);
        QCOMPARE(g.r().source, QStringLiteral("portal"));
        QVERIFY(g.r().diagnostics.join(u' ').contains(u"conflict"));
        m_portal.kill();
        QTRY_COMPARE(g.r().source, QStringLiteral("qt"));
        QCOMPARE(g.r().scheme, ColorScheme::Dark);
    }
    void s05_c13_injected()
    {
        startPortal({"--scheme", "2"});
        Rig g;
        SettableSource inj;
        inj.set(ColorScheme::Dark);
        g.injected = &inj;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::Ok);
        QCOMPARE(g.r().scheme, ColorScheme::Dark);
        QCOMPARE(g.r().source, QStringLiteral("injected"));
        inj.set(std::nullopt, EnvironmentStatus::SourceUnavailable);
        QCOMPARE(g.r().scheme, ColorScheme::Light); // not portal's value
        QCOMPARE(g.r().status, EnvironmentStatus::SourceUnavailable);
    }
    void s05_c14_lightFallback()
    {
        Rig g;
        QTRY_VERIFY(g.portal.detail().contains(u"no owner"));
        const Resolution r = resolve(ColorMode::System, std::nullopt,
                                     SourceSnapshot{g.portal.preference(), g.portal.status(), g.portal.detail()},
                                     SourceSnapshot{std::nullopt, EnvironmentStatus::NoPreference, {}});
        QCOMPARE(r.scheme, ColorScheme::Light);
        QVERIFY(r.diagnostics.join(u' ').contains(u"no owner for org.freedesktop.portal.Desktop"));
    }

    // ---- CODE-01: Read fallback ---------------------------------------------
    void read_fallbackCorrectReply()
    {
        startPortal({"--scheme", "1", "--no-readone"});
        Rig g;
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Dark));
        QVERIFY(g.portal.usesReadFallback());
        QVERIFY(g.portal.detail().startsWith(u"Read:"));
        QCOMPARE(m_portal.count("CALL ReadOne"), 1);
        QCOMPARE(m_portal.count("CALL Read"), 1);
    }
    void read_fallbackSingleWrapAccepted()
    {
        startPortal({"--scheme", "2", "--no-readone", "--read-single"});
        Rig g;
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Light));
    }
    void read_fallbackBadReply()
    {
        startPortal({"--scheme", "1", "--no-readone", "--read-bad"});
        Rig g;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::UnknownValue);
        QVERIFY2(g.portal.detail().contains(u"signature"), qPrintable(g.portal.detail()));
        QCOMPARE(g.r().scheme, ColorScheme::Light);
    }
    void read_fallbackBadValue()
    {
        startPortal({"--string-value", "--no-readone"});
        Rig g;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::UnknownValue);
    }
    void read_fallbackOwnerChange()
    {
        // a delayed Read reply from an owner that went away must be discarded
        startPortal({"--scheme", "1", "--no-readone", "--delay-first-ms", "600"});
        Rig g;
        QVERIFY(m_portal.waitFor("DELAYING"));
        m_portal.kill();
        QTRY_VERIFY(g.portal.detail().contains(u"owner lost"));
        startPortal({"--scheme", "2"}); // new owner supports ReadOne
        QTRY_COMPARE(g.portal.preference(), std::optional(ColorScheme::Light));
        QVERIFY(!g.portal.usesReadFallback());
        QTest::qWait(800);
        QCOMPARE(g.portal.preference(), std::optional(ColorScheme::Light));
    }
    void read_errors()
    {
        startPortal({"--not-found"});
        {
            Rig g;
            QTRY_VERIFY(g.portal.detail().contains(u"NotFound"));
            QCOMPARE(g.portal.status(), EnvironmentStatus::SourceUnavailable);
        }
        m_portal.clear();
        startPortal({"--fail"});
        Rig g;
        QTRY_COMPARE(g.portal.status(), EnvironmentStatus::ReadError);
    }

    // ---- runtime ---------------------------------------------------------------
    void runtime_explicitVersusEnvironment()
    {
        startPortal({"--scheme", "1"});
        auto *rt = ThemeRuntime::instance();
        QVERIFY(rt);
        // the runtime's portal client was created before this portal started; it follows the owner change
        QTRY_COMPARE(rt->resolution().source, QStringLiteral("portal"));
        QCOMPARE(resolvedScheme(), ColorScheme::Dark);
        setColorMode(ColorMode::Light);
        QCOMPARE(resolvedScheme(), ColorScheme::Light);
        m_portal.send("set 2");
        m_portal.send("set 1");
        QVERIFY(m_portal.waitFor("EMITTED 1"));
        QTest::qWait(100);
        QCOMPARE(resolvedScheme(), ColorScheme::Light); // environment does not change an explicit choice
        setColorMode(ColorMode::System);
        QCOMPARE(resolvedScheme(), ColorScheme::Dark);
        SettableSource inj;
        inj.set(std::nullopt);
        setAppearanceSource(&inj);
        QCOMPARE(resolvedScheme(), ColorScheme::Light);
        QCOMPARE(environmentStatus(), EnvironmentStatus::NoPreference);
        inj.set(ColorScheme::Dark);
        QCOMPARE(resolvedScheme(), ColorScheme::Dark);
        setAppearanceSource(nullptr);
        QCOMPARE(rt->resolution().source, QStringLiteral("portal"));
    }
    void runtime_writesNothing()
    {
        // only reading members were called on the portal, and nothing was
        // written to the private XDG directories or the home directory
        QVERIFY(!m_portal.output().contains("CALL Write"));
        const QString home = qEnvironmentVariable("TUXONUI_TEST_HOME");
        QVERIFY(!home.isEmpty());
        QDirIterator it(home, QDir::Files | QDir::Hidden | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);
        QStringList files;
        while (it.hasNext())
            files << it.next();
        // dbus-run-session may create its socket under XDG_RUNTIME_DIR; nothing else is allowed
        files.erase(std::remove_if(files.begin(), files.end(),
                                   [](const QString &f) { return f.contains(u"/runtime/"); }),
                    files.end());
        QVERIFY2(files.isEmpty(), qPrintable(files.join(u", ")));
    }
};

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    TstAppearance t;
    return QTest::qExec(&t, argc, argv);
}

#include "tst_appearance.moc"

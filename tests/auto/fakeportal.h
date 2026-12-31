// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Test helper: runs tests/support/fake_portal on the private test bus.
#pragma once

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QProcess>
#include <QtTest>
#include <memory>

inline bool portalRegistered()
{
    return QDBusConnection::sessionBus().interface()->isServiceRegistered(
        QStringLiteral("org.freedesktop.portal.Desktop")).value();
}

inline void requirePrivateBus()
{
    QVERIFY2(qgetenv("TUXONUI_TEST_PRIVATE_BUS") == "1", "run through tests/support/run-private.sh");
    QVERIFY(!qgetenv("DBUS_SESSION_BUS_ADDRESS").isEmpty());
    QVERIFY2(qgetenv("DBUS_SESSION_BUS_ADDRESS") != qgetenv("TUXONUI_TEST_USER_BUS"), "must not use the user's bus");
    QVERIFY(QDBusConnection::sessionBus().isConnected());
}

class FakePortal
{
public:
    FakePortal() = default;
    FakePortal(const FakePortal &) = delete;
    FakePortal &operator=(const FakePortal &) = delete;
    bool start(const QStringList &args)
    {
        m_proc = std::make_unique<QProcess>();
        m_proc->setProcessChannelMode(QProcess::ForwardedErrorChannel);
        QObject::connect(m_proc.get(), &QProcess::readyReadStandardOutput, [this] {
            m_out += m_proc->readAllStandardOutput();
        });
        m_proc->start(QStringLiteral(FAKE_PORTAL), args);
        if (!m_proc->waitForStarted())
            return false;
        if (!QTest::qWaitFor([this] { return m_out.contains("READY\n"); }, 5000))
            return false;
        return QTest::qWaitFor([] { return portalRegistered(); }, 5000);
    }
    void send(const QByteArray &cmd)
    {
        m_proc->write(cmd + '\n');
        m_proc->waitForBytesWritten();
    }
    int count(const QByteArray &line) const { return int(m_out.count(line + '\n')); }
    bool waitFor(const QByteArray &line, int n = 1)
    {
        return QTest::qWaitFor([&] { return count(line) >= n; }, 5000);
    }
    void kill()
    {
        if (!m_proc)
            return;
        m_proc->kill();
        m_proc->waitForFinished();
        m_proc.reset();
        if (!QTest::qWaitFor([] { return !portalRegistered(); }, 5000))
            qWarning("fake portal still registered after kill");
    }
    QByteArray output() const { return m_out; }
    void clear() { kill(); m_out.clear(); }
    ~FakePortal() { kill(); }

private:
    std::unique_ptr<QProcess> m_proc;
    QByteArray m_out;
};

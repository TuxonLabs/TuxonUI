// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Fake org.freedesktop.portal.Settings for TuxonUI tests. Refuses to run on a
// bus that the test runner has not marked private.
//
//   fake_portal [--scheme N] [--string-value] [--nested] [--no-settings]
//               [--no-readone] [--read-single] [--read-bad] [--delay-first-ms MS]
//               [--not-found] [--fail]
//   stdin: "set N" (emit SettingChanged), "set-nested", "quit"
//   stdout: READY, CALL <member>, DELAYING, EMITTED N
#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusVariant>
#include <QDBusVirtualObject>
#include <QSocketNotifier>
#include <QTimer>
#include <cstdio>
#include <unistd.h>

namespace {
const QString kService = QStringLiteral("org.freedesktop.portal.Desktop");
const QString kPath = QStringLiteral("/org/freedesktop/portal/desktop");
const QString kIface = QStringLiteral("org.freedesktop.portal.Settings");

void out(const QByteArray &line)
{
    std::printf("%s\n", line.constData());
    std::fflush(stdout);
}

class FakeSettings : public QDBusVirtualObject
{
public:
    uint scheme = 0;
    bool stringValue = false, nested = false, noSettings = false, noReadOne = false;
    bool readSingle = false, readBad = false, notFound = false, fail = false;
    int delayFirstMs = 0;
    int calls = 0;

    QDBusVariant value() const
    {
        const QVariant v = stringValue ? QVariant(QStringLiteral("dark")) : QVariant(scheme);
        return nested ? QDBusVariant(QVariant::fromValue(QDBusVariant(v))) : QDBusVariant(v);
    }
    QString introspect(const QString &) const override { return {}; }
    bool handleMessage(const QDBusMessage &m, const QDBusConnection &c) override
    {
        out("CALL " + m.member().toLatin1());
        if (m.interface() != kIface || noSettings) {
            c.send(m.createErrorReply(QStringLiteral("org.freedesktop.DBus.Error.UnknownInterface"), m.interface()));
            return true;
        }
        const bool readOne = m.member() == u"ReadOne";
        if (!(readOne || m.member() == u"Read") || (readOne && noReadOne)) {
            c.send(m.createErrorReply(QStringLiteral("org.freedesktop.DBus.Error.UnknownMethod"), m.member()));
            return true;
        }
        const QStringList a{m.arguments().value(0).toString(), m.arguments().value(1).toString()};
        if (notFound || a != QStringList{QStringLiteral("org.freedesktop.appearance"), QStringLiteral("color-scheme")}) {
            c.send(m.createErrorReply(QStringLiteral("org.freedesktop.portal.Error.NotFound"), a.join(u' ')));
            return true;
        }
        if (fail) {
            c.send(m.createErrorReply(QStringLiteral("org.freedesktop.DBus.Error.Failed"), QStringLiteral("broken")));
            return true;
        }
        QDBusMessage reply;
        if (readOne)
            reply = m.createReply(QVariant::fromValue(value()));
        else if (readBad)
            reply = m.createReply(QVariant(QStringLiteral("not a variant")));
        else if (readSingle)
            reply = m.createReply(QVariant::fromValue(value()));
        else // Read: the value wrapped in one more variant, as xdg-desktop-portal does
            reply = m.createReply(QVariant::fromValue(QDBusVariant(QVariant::fromValue(value()))));
        if (calls++ == 0 && delayFirstMs > 0) {
            out("DELAYING");
            QDBusConnection conn = c;
            QTimer::singleShot(delayFirstMs, [conn, reply]() mutable { conn.send(reply); });
        } else {
            c.send(reply);
        }
        return true;
    }
};
} // namespace

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    const QByteArray bus = qgetenv("DBUS_SESSION_BUS_ADDRESS");
    if (qgetenv("TUXONUI_TEST_PRIVATE_BUS") != "1" || bus.isEmpty() || bus == qgetenv("TUXONUI_TEST_USER_BUS")) {
        std::fprintf(stderr, "fake_portal: refusing to run outside a private test bus\n");
        return 2;
    }
    FakeSettings obj;
    const QStringList args = app.arguments();
    if (int i = args.indexOf(u"--scheme"); i > 0)
        obj.scheme = args.value(i + 1).toUInt();
    if (int i = args.indexOf(u"--delay-first-ms"); i > 0)
        obj.delayFirstMs = args.value(i + 1).toInt();
    obj.stringValue = args.contains(u"--string-value");
    obj.nested = args.contains(u"--nested");
    obj.noSettings = args.contains(u"--no-settings");
    obj.noReadOne = args.contains(u"--no-readone");
    obj.readSingle = args.contains(u"--read-single");
    obj.readBad = args.contains(u"--read-bad");
    obj.notFound = args.contains(u"--not-found");
    obj.fail = args.contains(u"--fail");

    auto conn = QDBusConnection::sessionBus();
    if (!conn.registerVirtualObject(kPath, &obj) || !conn.registerService(kService)) {
        std::fprintf(stderr, "fake_portal: registration failed: %s\n", qPrintable(conn.lastError().message()));
        return 3;
    }
    QSocketNotifier in(STDIN_FILENO, QSocketNotifier::Read);
    QObject::connect(&in, &QSocketNotifier::activated, [&] {
        char buf[256];
        const ssize_t n = ::read(STDIN_FILENO, buf, sizeof buf - 1);
        if (n <= 0) {
            app.quit();
            return;
        }
        buf[n] = 0;
        for (const QString &line : QString::fromLatin1(buf).split(u'\n', Qt::SkipEmptyParts)) {
            if (line == u"quit") {
                app.quit();
                return;
            }
            if (line.startsWith(u"set")) {
                if (line == u"set-nested")
                    obj.nested = true;
                else
                    obj.scheme = line.mid(4).toUInt();
                auto sig = QDBusMessage::createSignal(kPath, kIface, QStringLiteral("SettingChanged"));
                sig << QStringLiteral("org.freedesktop.appearance") << QStringLiteral("color-scheme")
                    << QVariant::fromValue(obj.value());
                conn.send(sig);
                out("EMITTED " + QByteArray::number(obj.scheme));
            }
        }
    });
    out("READY");
    return app.exec();
}

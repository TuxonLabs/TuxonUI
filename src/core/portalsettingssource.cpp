// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "portalsettingssource.h"

#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDBusServiceWatcher>

namespace TuxonUI::Internal {

namespace {
const QString kService = QStringLiteral("org.freedesktop.portal.Desktop");
const QString kPath = QStringLiteral("/org/freedesktop/portal/desktop");
const QString kInterface = QStringLiteral("org.freedesktop.portal.Settings");
const QString kNamespace = QStringLiteral("org.freedesktop.appearance");
const QString kKey = QStringLiteral("color-scheme");
constexpr int kTimeoutMs = 5000;

bool isVariant(const QVariant &v)
{
    return v.metaType() == QMetaType::fromType<QDBusVariant>();
}
} // namespace

PortalSettingsSource::PortalSettingsSource(const QDBusConnection &bus, QObject *parent)
    : AppearanceSource(parent)
    , m_bus(bus)
{
}

PortalSettingsSource::~PortalSettingsSource() = default;

void PortalSettingsSource::start()
{
    if (m_started)
        return;
    m_started = true;
    if (!m_bus.isConnected()) {
        apply(EnvironmentStatus::SourceUnavailable, std::nullopt, QStringLiteral("no session bus"));
        return;
    }
    m_watcher = new QDBusServiceWatcher(kService, m_bus, QDBusServiceWatcher::WatchForOwnerChange, this);
    connect(m_watcher, &QDBusServiceWatcher::serviceOwnerChanged, this,
            [this](const QString &, const QString &, const QString &newOwner) { onOwnerChanged(newOwner); });
    // A match rule only; it does not start the portal.
    m_bus.connect(kService, kPath, kInterface, QStringLiteral("SettingChanged"), this,
                  SLOT(onSettingChanged(QString,QString,QDBusVariant)));
    checkOwner();
}

void PortalSettingsSource::checkOwner()
{
    // Ask the bus daemon, not the portal: calling the portal could activate it.
    const quint64 generation = ++m_generation;
    QDBusMessage msg = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.DBus"),
                                                      QStringLiteral("/org/freedesktop/DBus"),
                                                      QStringLiteral("org.freedesktop.DBus"),
                                                      QStringLiteral("NameHasOwner"));
    msg << kService;
    auto *w = new QDBusPendingCallWatcher(m_bus.asyncCall(msg, kTimeoutMs), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [this, generation](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        if (generation != m_generation) {
            ++m_staleRejected;
            return;
        }
        const QDBusMessage reply = w->reply();
        if (reply.type() == QDBusMessage::ErrorMessage) {
            apply(EnvironmentStatus::ReadError, std::nullopt,
                  QStringLiteral("NameHasOwner failed: ") + reply.errorName());
            return;
        }
        if (!reply.arguments().value(0).toBool()) {
            apply(EnvironmentStatus::SourceUnavailable, std::nullopt, QStringLiteral("no owner for ") + kService);
            return;
        }
        request(Method::ReadOne);
    });
}

void PortalSettingsSource::onOwnerChanged(const QString &newOwner)
{
    ++m_generation; // replies from the previous owner are stale
    m_readFallback = false;
    if (newOwner.isEmpty()) {
        apply(EnvironmentStatus::SourceUnavailable, std::nullopt, QStringLiteral("portal owner lost"));
        return;
    }
    apply(EnvironmentStatus::SourceUnavailable, std::nullopt, QStringLiteral("portal owner changed, reading again"));
    request(Method::ReadOne);
}

void PortalSettingsSource::request(Method method)
{
    const quint64 generation = ++m_generation;
    QDBusMessage msg = QDBusMessage::createMethodCall(kService, kPath, kInterface,
                                                      method == Method::ReadOne ? QStringLiteral("ReadOne")
                                                                                : QStringLiteral("Read"));
    msg << kNamespace << kKey;
    msg.setAutoStartService(false);
    ++m_callsSent;
    auto *w = new QDBusPendingCallWatcher(m_bus.asyncCall(msg, kTimeoutMs), this);
    connect(w, &QDBusPendingCallWatcher::finished, this, [this, generation, method](QDBusPendingCallWatcher *w) {
        w->deleteLater();
        onReply(generation, method, w->reply());
    });
}

void PortalSettingsSource::onReply(quint64 generation, Method method, const QDBusMessage &reply)
{
    if (generation != m_generation) { // newer information arrived meanwhile
        ++m_staleRejected;
        return;
    }
    const QString origin = method == Method::ReadOne ? QStringLiteral("ReadOne") : QStringLiteral("Read");
    if (reply.type() == QDBusMessage::ErrorMessage) {
        const QString e = reply.errorName();
        const QString text = QStringLiteral("%1: %2: %3").arg(origin, e, reply.errorMessage());
        if (e == u"org.freedesktop.DBus.Error.UnknownMethod" && method == Method::ReadOne) {
            m_readFallback = true; // a portal older than Settings version 2
            request(Method::Read);
        } else if (e == u"org.freedesktop.DBus.Error.UnknownMethod" || e == u"org.freedesktop.DBus.Error.UnknownInterface"
                   || e == u"org.freedesktop.DBus.Error.UnknownObject" || e == u"org.freedesktop.DBus.Error.ServiceUnknown"
                   || e == u"org.freedesktop.DBus.Error.NameHasNoOwner") {
            apply(EnvironmentStatus::SourceUnavailable, std::nullopt, text);
        } else if (e == u"org.freedesktop.portal.Error.NotFound") {
            apply(EnvironmentStatus::SourceUnavailable, std::nullopt, text);
        } else {
            apply(EnvironmentStatus::ReadError, std::nullopt, text);
        }
        return;
    }
    if (reply.signature() != u"v" || reply.arguments().size() != 1 || !isVariant(reply.arguments().constFirst())) {
        apply(EnvironmentStatus::UnknownValue, std::nullopt,
              QStringLiteral("%1: reply signature '%2', expected 'v'").arg(origin, reply.signature()));
        return;
    }
    QVariant value = reply.arguments().constFirst().value<QDBusVariant>().variant();
    // Read wraps the value in one more variant (xdg-desktop-portal); accept it
    // there, and only one level.
    if (method == Method::Read && isVariant(value))
        value = value.value<QDBusVariant>().variant();
    interpret(value, origin);
}

void PortalSettingsSource::interpret(const QVariant &value, const QString &origin)
{
    if (isVariant(value)) {
        apply(EnvironmentStatus::UnknownValue, std::nullopt, origin + QStringLiteral(": nested variant"));
        return;
    }
    if (value.metaType() != QMetaType::fromType<uint>()) {
        apply(EnvironmentStatus::UnknownValue, std::nullopt,
              QStringLiteral("%1: type %2, expected uint32").arg(origin, QString::fromLatin1(value.typeName())));
        return;
    }
    switch (value.toUInt()) {
    case 0:
        apply(EnvironmentStatus::NoPreference, std::nullopt, origin + QStringLiteral(": 0 (no preference)"));
        break;
    case 1:
        apply(EnvironmentStatus::Ok, ColorScheme::Dark, origin + QStringLiteral(": 1 (prefer dark)"));
        break;
    case 2:
        apply(EnvironmentStatus::Ok, ColorScheme::Light, origin + QStringLiteral(": 2 (prefer light)"));
        break;
    default:
        apply(EnvironmentStatus::UnknownValue, std::nullopt,
              QStringLiteral("%1: unknown value %2").arg(origin).arg(value.toUInt()));
    }
}

void PortalSettingsSource::onSettingChanged(const QString &ns, const QString &key, const QDBusVariant &value)
{
    if (ns != kNamespace || key != kKey)
        return;
    ++m_generation; // any pending reply is now stale
    interpret(value.variant(), QStringLiteral("SettingChanged"));
}

void PortalSettingsSource::apply(EnvironmentStatus status, std::optional<ColorScheme> preference, const QString &detail)
{
    if (status == m_status && preference == m_preference && detail == m_detail)
        return;
    m_status = status;
    m_preference = preference;
    m_detail = detail;
    qCDebug(lcPortal) << statusName(status) << detail;
    Q_EMIT changed();
}

} // namespace TuxonUI::Internal

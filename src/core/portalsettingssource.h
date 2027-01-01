// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <TuxonUI/appearancesource.h>

#include <QDBusConnection>
#include <QDBusVariant>

class QDBusMessage;
class QDBusServiceWatcher;

namespace TuxonUI::Internal {

// Read-only client of org.freedesktop.portal.Settings for
// org.freedesktop.appearance color-scheme (ARCHITECTURE §4.2):
// - asynchronous ReadOne, and Read when the portal has no ReadOne;
// - strict validation of the reply type and value;
// - SettingChanged and owner changes (loss, restart);
// - replies that are older than the newest information are rejected;
// - never D-Bus-activates the portal: the owner is checked first and every
//   call is sent with auto-start disabled.
// It writes nothing, owns no bus name and exports no object.
class TUXONUI_INTERNAL_EXPORT PortalSettingsSource : public AppearanceSource
{
    Q_OBJECT
public:
    enum class Method { ReadOne, Read };

    explicit PortalSettingsSource(const QDBusConnection &bus, QObject *parent = nullptr);
    ~PortalSettingsSource() override;

    void start();

    std::optional<ColorScheme> preference() const override { return m_preference; }
    EnvironmentStatus status() const override { return m_status; }
    QString detail() const override { return m_detail; }

    // Diagnostics for tests.
    int staleRepliesRejected() const { return m_staleRejected; }
    int callsSent() const { return m_callsSent; }
    bool usesReadFallback() const { return m_readFallback; }

private Q_SLOTS:
    void onSettingChanged(const QString &ns, const QString &key, const QDBusVariant &value);

private:
    void checkOwner();
    void onOwnerChanged(const QString &newOwner);
    void request(Method method);
    void onReply(quint64 generation, Method method, const QDBusMessage &reply);
    void interpret(const QVariant &value, const QString &origin);
    void apply(EnvironmentStatus status, std::optional<ColorScheme> preference, const QString &detail);

    QDBusConnection m_bus;
    QDBusServiceWatcher *m_watcher = nullptr;
    quint64 m_generation = 0; // bumped by every newer piece of information
    bool m_started = false;
    bool m_readFallback = false;
    int m_staleRejected = 0;
    int m_callsSent = 0;
    std::optional<ColorScheme> m_preference;
    EnvironmentStatus m_status = EnvironmentStatus::SourceUnavailable;
    QString m_detail = QStringLiteral("not started");
};

} // namespace TuxonUI::Internal

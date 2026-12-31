// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
#pragma once

#include <QGuiApplication>
#include <QMetaProperty>
#include <QObject>
#include <QQuickItem>
#include <QQuickWindow>
#include <QScreen>
#include <QtQml/qqmlregistration.h>

// Helpers of the Gallery: token paths, the start-up scale of Qt and
// screenshots. No visual values.
class GalleryTools : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("created by main.cpp")
    Q_PROPERTY(QString qtScaleFactor READ qtScaleFactor CONSTANT FINAL)
    Q_PROPERTY(QString platform READ platform CONSTANT FINAL)
    Q_PROPERTY(QString version READ version CONSTANT FINAL)
public:
    explicit GalleryTools(QString version, QObject *parent = nullptr)
        : QObject(parent), m_version(std::move(version)) {}

    // Leaf paths of a token group (e.g. Theme.colors), in declaration order.
    Q_INVOKABLE QStringList leaves(QObject *group, const QString &prefix = {}) const
    {
        QStringList out;
        if (!group)
            return out;
        const QMetaObject *mo = group->metaObject();
        for (int i = mo->propertyOffset(); i < mo->propertyCount(); ++i) {
            const QMetaProperty p = mo->property(i);
            const QString path = prefix.isEmpty() ? QString::fromLatin1(p.name())
                                                  : prefix + u'.' + QLatin1String(p.name());
            if (auto *child = p.read(group).value<QObject *>())
                out << leaves(child, path);
            else
                out << path;
        }
        return out;
    }

    // Value of a token path in a group, e.g. value(Theme.colors, "text.primary").
    Q_INVOKABLE QVariant value(QObject *group, const QString &path) const
    {
        QObject *node = group;
        const QStringList parts = path.split(u'.');
        for (int i = 0; node && i < parts.size(); ++i) {
            const QVariant v = node->property(parts.at(i).toLatin1().constData());
            if (i == parts.size() - 1)
                return v;
            node = v.value<QObject *>();
        }
        return {};
    }

    // Scale chosen when Qt starts (QT_SCALE_FACTOR); "1" when not set.
    QString qtScaleFactor() const
    {
        const QByteArray v = qgetenv("QT_SCALE_FACTOR");
        return v.isEmpty() ? QStringLiteral("1") : QString::fromLocal8Bit(v);
    }
    QString platform() const { return QGuiApplication::platformName(); }
    QString version() const { return m_version; }

    // Save an image of the window; used by --screenshot.
    Q_INVOKABLE bool saveWindow(QQuickWindow *window, const QString &file) const
    {
        return window && window->grabWindow().save(file);
    }
    Q_INVOKABLE void quit(int code) const { QCoreApplication::exit(code); }

private:
    QString m_version;
};

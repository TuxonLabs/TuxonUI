// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
#pragma once

#include <TuxonUI/effectssource.h>

#include <QMetaProperty>
#include <QObject>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

// Demo switch shown in QML: whether the stand-in adapter reports a
// transparency capability.
class DemoEffects : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("created by main.cpp")
    Q_PROPERTY(bool transparencyCapable READ transparencyCapable WRITE setTransparencyCapable NOTIFY changed FINAL)
public:
    bool transparencyCapable() const { return m_capable; }
    void setTransparencyCapable(bool on)
    {
        if (on != m_capable) {
            m_capable = on;
            Q_EMIT changed();
        }
    }

Q_SIGNALS:
    void changed();

private:
    bool m_capable = false;
};

// Stand-in for an environment adapter: it reports the capability chosen in
// the demo. The library itself never guesses it (unknown = none).
class DemoEffectsSource : public TuxonUI::EffectsSource
{
    Q_OBJECT
public:
    explicit DemoEffectsSource(const DemoEffects *demo)
        : m_demo(demo)
    {
        connect(demo, &DemoEffects::changed, this, &TuxonUI::EffectsSource::changed);
    }
    TuxonUI::EffectsPreferences preferences() const override { return {}; }
    TuxonUI::EffectsCapabilities capabilities() const override
    {
        TuxonUI::EffectsCapabilities c;
        if (m_demo->transparencyCapable())
            c.transparency = true; // otherwise unknown
        return c;
    }

private:
    const DemoEffects *m_demo;
};

// Lists the leaf paths of a token group by walking its properties, so the
// demo shows every token without keeping its own copy of the list.
class DemoTools : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("created by main.cpp")
public:
    Q_INVOKABLE QStringList leaves(QObject *group, const QString &prefix = {}) const
    {
        QStringList out;
        if (!group)
            return out;
        const QMetaObject *mo = group->metaObject();
        for (int i = mo->propertyOffset(); i < mo->propertyCount(); ++i) {
            const QMetaProperty p = mo->property(i);
            const QString path = prefix.isEmpty() ? QString::fromLatin1(p.name()) : prefix + u'.' + QLatin1String(p.name());
            if (auto *child = p.read(group).value<QObject *>())
                out << leaves(child, path);
            else
                out << path;
        }
        return out;
    }
};

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
#pragma once

#include <TuxonUI/effectssource.h>

#include <QObject>
#include <QtQml/qqmlregistration.h>

// Effect settings of the "Appearance & Effects" page. The capability is
// simulated: the Gallery does not blur the desktop.
class GalleryEffects : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("created by main.cpp")
    Q_PROPERTY(bool effectsEnabled READ effectsEnabled WRITE setEffectsEnabled NOTIFY changed FINAL)
    Q_PROPERTY(bool transparencyEnabled READ transparencyEnabled WRITE setTransparencyEnabled NOTIFY changed FINAL)
    Q_PROPERTY(bool transparencyCapable READ transparencyCapable WRITE setTransparencyCapable NOTIFY changed FINAL)
public:
    using QObject::QObject;

    bool effectsEnabled() const { return m_prefs.effectsEnabled; }
    void setEffectsEnabled(bool on) { update(m_prefs.effectsEnabled, on); }
    bool transparencyEnabled() const { return m_prefs.transparencyEnabled; }
    void setTransparencyEnabled(bool on) { update(m_prefs.transparencyEnabled, on); }
    bool transparencyCapable() const { return m_capable; }
    void setTransparencyCapable(bool on) { update(m_capable, on); }

    TuxonUI::EffectsPreferences preferences() const { return m_prefs; }
    TuxonUI::EffectsCapabilities capabilities() const
    {
        TuxonUI::EffectsCapabilities c;
        if (m_capable)
            c.transparency = true; // otherwise unknown, which counts as none
        return c;
    }

Q_SIGNALS:
    void changed();

private:
    void update(bool &field, bool on)
    {
        if (field != on) {
            field = on;
            Q_EMIT changed();
        }
    }
    TuxonUI::EffectsPreferences m_prefs;
    bool m_capable = false;
};

// Simulated environment adapter: hands the Gallery settings to TuxonUI.
class GalleryEffectsSource : public TuxonUI::EffectsSource
{
    Q_OBJECT
public:
    explicit GalleryEffectsSource(const GalleryEffects *settings)
        : m_settings(settings)
    {
        connect(settings, &GalleryEffects::changed, this, &TuxonUI::EffectsSource::changed);
    }
    TuxonUI::EffectsPreferences preferences() const override { return m_settings->preferences(); }
    TuxonUI::EffectsCapabilities capabilities() const override { return m_settings->capabilities(); }

private:
    const GalleryEffects *m_settings;
};

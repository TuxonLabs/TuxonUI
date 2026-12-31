// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <TuxonUI/global.h>

#include <QObject>
#include <optional>

namespace TuxonUI {

// What the user wants (ADAPTIVE-GLASS §6, "User Preferences").
struct EffectsPreferences
{
    bool effectsEnabled = true;
    bool transparencyEnabled = true;
    bool blurEnabled = true;
    bool reducedTransparency = false;
};

// What the system guarantees (ADAPTIVE-GLASS §6, "System Capabilities").
// An unknown capability (nullopt) counts as missing.
struct EffectsCapabilities
{
    std::optional<bool> transparency;
    std::optional<bool> blur;
};

// Adapter that supplies preferences and capabilities, e.g. from TDE.
// Without one, every capability is unknown, so surfaces are Opaque.
class TUXONUI_EXPORT EffectsSource : public QObject
{
    Q_OBJECT
public:
    explicit EffectsSource(QObject *parent = nullptr);
    ~EffectsSource() override;

    virtual EffectsPreferences preferences() const = 0;
    virtual EffectsCapabilities capabilities() const = 0;

Q_SIGNALS:
    void changed();
};

} // namespace TuxonUI

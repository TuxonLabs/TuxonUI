// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <TuxonUI/global.h>

#include <QObject>
#include <QString>
#include <optional>

namespace TuxonUI {

// Colour scheme the library shows (Color System §5.3).
enum class ColorScheme { Light, Dark };

// The application's own choice. The application stores it; the library only
// interprets it and writes nothing (ARCHITECTURE §4.1).
enum class ColorMode { System, Light, Dark };

// Diagnostic state of the environment preference (Color System §5.6).
enum class EnvironmentStatus { Ok, NoPreference, SourceUnavailable, ReadError, UnknownValue };

// Source of the environment's light/dark preference.
//
// An object of a subclass passed to setAppearanceSource() is the injected,
// authoritative source of ARCHITECTURE §4.2: while it is set, the portal and
// Qt are not consulted, and no preference from it gives Light.
class TUXONUI_EXPORT AppearanceSource : public QObject
{
    Q_OBJECT
public:
    explicit AppearanceSource(QObject *parent = nullptr);
    ~AppearanceSource() override;

    // The preference, or nullopt when the source gives none.
    virtual std::optional<ColorScheme> preference() const = 0;
    // Why there is no preference; Ok whenever preference() has a value.
    virtual EnvironmentStatus status() const = 0;
    // Human-readable detail for diagnostics; never shown to end users.
    virtual QString detail() const;

Q_SIGNALS:
    // Emitted whenever preference(), status() or detail() changes.
    void changed();
};

// Name of a status as used in diagnostics: "ok", "no-preference",
// "source-unavailable", "read-error" or "unknown-value".
TUXONUI_EXPORT QString statusName(EnvironmentStatus status);

} // namespace TuxonUI

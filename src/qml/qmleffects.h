// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// QML singleton Effects: Resolved Effects of ADAPTIVE-GLASS §6.1 (D09).
class TUXONUI_INTERNAL_EXPORT QmlEffects : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Effects)
    QML_SINGLETON
    Q_PROPERTY(bool transparencyAllowed READ transparencyAllowed NOTIFY changed FINAL)
    Q_PROPERTY(bool blurAllowed READ blurAllowed NOTIFY changed FINAL)
    Q_PROPERTY(bool reducedTransparency READ reducedTransparency WRITE setReducedTransparency NOTIFY changed FINAL)
    Q_PROPERTY(QString diagnostics READ diagnostics NOTIFY changed FINAL)
public:
    enum Material { Opaque = 0, Tinted = 1 };
    Q_ENUM(Material)

    explicit QmlEffects(QObject *parent = nullptr);
    bool transparencyAllowed() const;
    bool blurAllowed() const;
    // Reduced transparency in effect: requested by the application or the source.
    bool reducedTransparency() const;
    // Sets the application's own request; the source's request still applies.
    void setReducedTransparency(bool reduced);
    QString diagnostics() const;
    Q_INVOKABLE int resolveMaterial(int requested) const;

Q_SIGNALS:
    void changed();
};

} // namespace TuxonUI::Internal

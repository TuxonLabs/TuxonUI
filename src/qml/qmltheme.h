// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include "tuxonui_tokens_gen.h"

#include <QObject>
#include <QStringList>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// QML singleton Theme: per-engine view of the process-wide ThemeRuntime.
class TUXONUI_INTERNAL_EXPORT QmlTheme : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Theme)
    QML_SINGLETON
    Q_CLASSINFO("RegisterEnumClassesUnscoped", "false")
    Q_PROPERTY(TuxonUI::Tokens::Colors *colors READ colors CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Tokens::Foundation *foundation READ foundation CONSTANT FINAL)
    Q_PROPERTY(Mode mode READ mode WRITE setMode NOTIFY modeChanged FINAL)
    Q_PROPERTY(Scheme resolvedScheme READ resolvedScheme NOTIFY resolvedSchemeChanged FINAL)
    Q_PROPERTY(QString environmentStatus READ environmentStatus NOTIFY resolutionChanged FINAL)
    Q_PROPERTY(QString source READ source NOTIFY resolutionChanged FINAL)
    Q_PROPERTY(QStringList diagnostics READ diagnostics NOTIFY resolutionChanged FINAL)
    Q_PROPERTY(double textScale READ textScale WRITE setTextScale NOTIFY textScaleChanged FINAL)
    Q_PROPERTY(bool reducedMotion READ reducedMotion WRITE setReducedMotion NOTIFY reducedMotionChanged FINAL)
    Q_PROPERTY(QString tokensVersion READ tokensVersion CONSTANT FINAL)
    Q_PROPERTY(QString foundationTokensVersion READ foundationTokensVersion CONSTANT FINAL)
    Q_PROPERTY(QString libraryVersion READ libraryVersion CONSTANT FINAL)
public:
    enum class Mode { System, Light, Dark };
    Q_ENUM(Mode)
    enum class Scheme { Light, Dark };
    Q_ENUM(Scheme)

    explicit QmlTheme(QObject *parent = nullptr);
    ~QmlTheme() override;
    static int liveInstances();

    Tokens::Colors *colors() const { return m_colors; }
    Tokens::Foundation *foundation() const { return m_foundation; }
    Mode mode() const;
    void setMode(Mode mode);
    Scheme resolvedScheme() const { return m_dark ? Scheme::Dark : Scheme::Light; }
    QString environmentStatus() const;
    QString source() const;
    QStringList diagnostics() const;
    double textScale() const;
    void setTextScale(double scale);
    bool reducedMotion() const;
    void setReducedMotion(bool reduced);
    QString tokensVersion() const;
    QString foundationTokensVersion() const;
    QString libraryVersion() const;

Q_SIGNALS:
    void modeChanged();
    void resolvedSchemeChanged();
    void resolutionChanged();
    void textScaleChanged();
    void reducedMotionChanged();

private:
    void syncScheme();

    bool m_dark = false;
    Tokens::Colors *m_colors;
    Tokens::Foundation *m_foundation;
};

} // namespace TuxonUI::Internal

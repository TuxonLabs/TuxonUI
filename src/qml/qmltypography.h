// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <QFont>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// One type role (Typography System §3). Sizes are logical pixels: Qt applies
// the device pixel ratio, so HiDPI is never multiplied in twice.
class TUXONUI_INTERNAL_EXPORT TypeRole : public QObject
{
    Q_OBJECT
    QML_ANONYMOUS
    Q_PROPERTY(int pixelSize READ pixelSize NOTIFY changed FINAL)
    Q_PROPERTY(int lineHeight READ lineHeight NOTIFY changed FINAL)
    Q_PROPERTY(int weight READ weight CONSTANT FINAL)
    Q_PROPERTY(QFont font READ font NOTIFY changed FINAL)
public:
    TypeRole(const char *role, QObject *parent);
    int pixelSize() const;
    int lineHeight() const;
    int weight() const { return m_weight; }
    QFont font() const;

Q_SIGNALS:
    void changed();

private:
    int m_size = 0;
    int m_lineHeight = 0;
    int m_weight = 400;
};

// QML singleton Typography.
class TUXONUI_INTERNAL_EXPORT QmlTypography : public QObject
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Typography)
    QML_SINGLETON
    Q_PROPERTY(QString family READ family CONSTANT FINAL)
    Q_PROPERTY(QString requestedFamily READ requestedFamily CONSTANT FINAL)
    Q_PROPERTY(QString familyStatus READ familyStatus CONSTANT FINAL)
    Q_PROPERTY(QString diagnostics READ diagnostics CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Internal::TypeRole *caption READ caption CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Internal::TypeRole *body READ body CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Internal::TypeRole *bodyLarge READ bodyLarge CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Internal::TypeRole *heading READ heading CONSTANT FINAL)
    Q_PROPERTY(TuxonUI::Internal::TypeRole *title READ title CONSTANT FINAL)
public:
    explicit QmlTypography(QObject *parent = nullptr);
    QString family() const;
    QString requestedFamily() const;
    QString familyStatus() const;
    QString diagnostics() const;
    TypeRole *caption() const { return m_caption; }
    TypeRole *body() const { return m_body; }
    TypeRole *bodyLarge() const { return m_bodyLarge; }
    TypeRole *heading() const { return m_heading; }
    TypeRole *title() const { return m_title; }

private:
    TypeRole *m_caption;
    TypeRole *m_body;
    TypeRole *m_bodyLarge;
    TypeRole *m_heading;
    TypeRole *m_title;
};

// Scaled size of Typography System §5: round(value × textScale), at least 1.
TUXONUI_INTERNAL_EXPORT int scaledSize(int value, double scale);
TUXONUI_INTERNAL_EXPORT int foundationNumber(const char *path);
TUXONUI_INTERNAL_EXPORT QString foundationText(const char *path);

} // namespace TuxonUI::Internal

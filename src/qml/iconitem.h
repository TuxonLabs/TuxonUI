// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include "internal.h"

#include <QColor>
#include <QQuickPaintedItem>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// Icon: shows a named icon of the system icon theme (QIcon::fromTheme), drawn
// in one colour. The library does not choose an icon set (VB-TBD-03).
// Without an explicit color the icon uses the token text.primary and follows
// theme changes.
class TUXONUI_INTERNAL_EXPORT IconItem : public QQuickPaintedItem
{
    Q_OBJECT
    QML_NAMED_ELEMENT(Icon)
    Q_PROPERTY(QString name READ name WRITE setName NOTIFY nameChanged FINAL)
    Q_PROPERTY(QColor color READ color WRITE setColor RESET resetColor NOTIFY colorChanged FINAL)
    Q_PROPERTY(bool valid READ isValid NOTIFY validChanged FINAL)
public:
    explicit IconItem(QQuickItem *parent = nullptr);
    QString name() const { return m_name; }
    void setName(const QString &name);
    QColor color() const;
    void setColor(const QColor &color);
    void resetColor();
    bool isValid() const { return m_valid; }
    void paint(QPainter *painter) override;

Q_SIGNALS:
    void nameChanged();
    void colorChanged();
    void validChanged();

private:
    void updateValid();

    QString m_name;
    QColor m_color;
    bool m_explicitColor = false;
    bool m_valid = false;
};

} // namespace TuxonUI::Internal

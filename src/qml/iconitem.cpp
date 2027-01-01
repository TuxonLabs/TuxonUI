// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "iconitem.h"

#include "qmltypography.h"
#include "themeruntime.h"
#include "tuxonui_tokens_gen.h"

#include <QIcon>
#include <QPainter>
#include <QQuickWindow>

namespace TuxonUI::Internal {

namespace {
QColor textPrimary()
{
    auto *rt = ThemeRuntime::instance();
    const bool dark = rt && rt->resolution().scheme == ColorScheme::Dark;
    for (const auto &entry : Tokens::kColorTable)
        if (qstrcmp(entry.path, "text.primary") == 0)
            return QColor::fromRgba(dark ? entry.dark : entry.light);
    qFatal("TuxonUI: no colour token text.primary");
}
} // namespace

IconItem::IconItem(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    const int size = foundationNumber("size.icon");
    setImplicitSize(size, size);
    if (auto *rt = ThemeRuntime::instance())
        connect(rt, &ThemeRuntime::schemeChanged, this, [this] {
            if (!m_explicitColor) {
                Q_EMIT colorChanged();
                update();
            }
        });
}

void IconItem::setName(const QString &name)
{
    if (name == m_name)
        return;
    m_name = name;
    updateValid();
    Q_EMIT nameChanged();
    update();
}

QColor IconItem::color() const
{
    return m_explicitColor ? m_color : textPrimary();
}

void IconItem::setColor(const QColor &color)
{
    if (m_explicitColor && color == m_color)
        return;
    m_color = color;
    m_explicitColor = true;
    Q_EMIT colorChanged();
    update();
}

void IconItem::resetColor()
{
    if (!m_explicitColor)
        return;
    m_explicitColor = false;
    Q_EMIT colorChanged();
    update();
}

void IconItem::updateValid()
{
    const bool valid = !m_name.isEmpty() && !QIcon::fromTheme(m_name).isNull();
    if (valid != m_valid) {
        m_valid = valid;
        Q_EMIT validChanged();
    }
}

void IconItem::paint(QPainter *painter)
{
    if (!m_valid || width() <= 0 || height() <= 0)
        return;
    const qreal dpr = window() ? window()->effectiveDevicePixelRatio() : 1.0;
    const QSize logical(qRound(width()), qRound(height()));
    QPixmap pm = QIcon::fromTheme(m_name).pixmap(logical, dpr);
    if (pm.isNull())
        return;
    QPainter p(&pm);
    p.setCompositionMode(QPainter::CompositionMode_SourceIn);
    p.fillRect(pm.rect(), color()); // one colour from the tokens
    p.end();
    const QSizeF drawn = pm.deviceIndependentSize();
    painter->drawPixmap(QPointF((width() - drawn.width()) / 2, (height() - drawn.height()) / 2), pm);
}

} // namespace TuxonUI::Internal

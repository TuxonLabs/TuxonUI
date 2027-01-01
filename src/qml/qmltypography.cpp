// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "qmltypography.h"

#include "themeruntime.h"
#include "tuxonui_tokens_gen.h"

#include <cmath>

namespace TuxonUI::Internal {

int foundationNumber(const char *path)
{
    for (const auto &entry : Tokens::kFoundationTable)
        if (qstrcmp(entry.path, path) == 0)
            return entry.number;
    qFatal("TuxonUI: no foundation token %s", path); // the generator guarantees every path
}

QString foundationText(const char *path)
{
    for (const auto &entry : Tokens::kFoundationTable)
        if (qstrcmp(entry.path, path) == 0 && entry.text)
            return QString::fromUtf8(entry.text);
    qFatal("TuxonUI: no foundation token %s", path);
}

int scaledSize(int value, double scale)
{
    return qMax(1, int(std::lround(value * scale)));
}

namespace {
double currentScale()
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->textScale() : 1.0;
}
} // namespace

TypeRole::TypeRole(const char *role, QObject *parent)
    : QObject(parent)
{
    const QByteArray r(role);
    m_size = foundationNumber(QByteArray("type." + r).constData());
    m_lineHeight = foundationNumber(QByteArray("typeLineHeight." + r).constData());
    m_weight = foundationNumber(QByteArray("typeWeight." + r).constData());
    if (auto *rt = ThemeRuntime::instance())
        connect(rt, &ThemeRuntime::textScaleChanged, this, &TypeRole::changed);
}

int TypeRole::pixelSize() const { return scaledSize(m_size, currentScale()); }
int TypeRole::lineHeight() const { return scaledSize(m_lineHeight, currentScale()); }

QFont TypeRole::font() const
{
    QFont f;
    auto *rt = ThemeRuntime::instance();
    f.setFamilies({rt ? rt->fontChoice().family : foundationText("type.family")});
    f.setPixelSize(pixelSize());
    f.setWeight(QFont::Weight(m_weight));
    return f;
}

QmlTypography::QmlTypography(QObject *parent)
    : QObject(parent)
    , m_caption(new TypeRole("caption", this))
    , m_body(new TypeRole("body", this))
    , m_bodyLarge(new TypeRole("bodyLarge", this))
    , m_heading(new TypeRole("heading", this))
    , m_title(new TypeRole("title", this))
{
}

QString QmlTypography::family() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->fontChoice().family : QString();
}

QString QmlTypography::requestedFamily() const { return foundationText("type.family"); }

QString QmlTypography::familyStatus() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->fontChoice().status : QStringLiteral("system");
}

QString QmlTypography::diagnostics() const
{
    auto *rt = ThemeRuntime::instance();
    return rt ? rt->fontChoice().diagnostics : QString();
}

} // namespace TuxonUI::Internal

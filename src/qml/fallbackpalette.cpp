// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "fallbackpalette.h"

#include "qmltypography.h"
#include "themeruntime.h"
#include "tuxonui_tokens_gen.h"

#include <TuxonUI/runtime.h>

#include <QFont>
#include <QGuiApplication>
#include <QPalette>
#include <QPointer>
#include <QQuickStyle>

namespace TuxonUI::Internal {

namespace {
QPointer<QObject> s_guard;

QColor token(const char *path, bool dark)
{
    for (const auto &entry : Tokens::kColorTable)
        if (qstrcmp(entry.path, path) == 0)
            return QColor::fromRgba(dark ? entry.dark : entry.light);
    qFatal("TuxonUI: no colour token %s", path);
}

// Palette roles read by the Basic controls, mapped to semantic tokens
// (documented in docs/library/STYLE.md, fallback style).
QPalette paletteFor(bool dark)
{
    const auto t = [dark](const char *path) { return token(path, dark); };
    QPalette p;
    for (const auto group : {QPalette::Active, QPalette::Inactive}) {
        p.setColor(group, QPalette::Window, t("background.primary"));
        p.setColor(group, QPalette::WindowText, t("text.primary"));
        p.setColor(group, QPalette::Base, t("surface.base"));
        p.setColor(group, QPalette::AlternateBase, t("background.secondary"));
        p.setColor(group, QPalette::Text, t("text.primary"));
        p.setColor(group, QPalette::PlaceholderText, t("text.secondary"));
        p.setColor(group, QPalette::Button, t("surface.base"));
        p.setColor(group, QPalette::ButtonText, t("text.primary"));
        p.setColor(group, QPalette::BrightText, t("accent.foreground"));
        p.setColor(group, QPalette::Highlight, t("accent.primary"));
        p.setColor(group, QPalette::HighlightedText, t("accent.foreground"));
        p.setColor(group, QPalette::Accent, t("accent.primary"));
        p.setColor(group, QPalette::Link, t("accent.text"));
        p.setColor(group, QPalette::LinkVisited, t("accent.text"));
        p.setColor(group, QPalette::ToolTipBase, t("surface.overlay"));
        p.setColor(group, QPalette::ToolTipText, t("text.primary"));
        // Bevel roles: Basic draws borders and pressed fills with them.
        p.setColor(group, QPalette::Light, t("surface.base"));
        p.setColor(group, QPalette::Midlight, t("state.hover"));
        p.setColor(group, QPalette::Mid, t("border.control"));
        p.setColor(group, QPalette::Dark, t("border.control"));
        p.setColor(group, QPalette::Shadow, t("border.strong"));
    }
    const auto g = QPalette::Disabled;
    p.setColor(g, QPalette::Window, t("background.primary"));
    p.setColor(g, QPalette::WindowText, t("text.disabled"));
    p.setColor(g, QPalette::Base, t("state.disabled"));
    p.setColor(g, QPalette::AlternateBase, t("background.secondary"));
    p.setColor(g, QPalette::Text, t("text.disabled"));
    p.setColor(g, QPalette::PlaceholderText, t("text.disabled"));
    p.setColor(g, QPalette::Button, t("state.disabled"));
    p.setColor(g, QPalette::ButtonText, t("text.disabled"));
    p.setColor(g, QPalette::BrightText, t("text.disabled"));
    p.setColor(g, QPalette::Highlight, t("state.disabled"));
    p.setColor(g, QPalette::HighlightedText, t("text.disabled"));
    p.setColor(g, QPalette::Accent, t("state.disabled"));
    p.setColor(g, QPalette::Link, t("text.disabled"));
    p.setColor(g, QPalette::LinkVisited, t("text.disabled"));
    p.setColor(g, QPalette::ToolTipBase, t("surface.overlay"));
    p.setColor(g, QPalette::ToolTipText, t("text.disabled"));
    p.setColor(g, QPalette::Light, t("state.disabled"));
    p.setColor(g, QPalette::Midlight, t("state.disabled"));
    p.setColor(g, QPalette::Mid, t("border.subtle"));
    p.setColor(g, QPalette::Dark, t("border.subtle"));
    p.setColor(g, QPalette::Shadow, t("border.subtle"));
    return p;
}

void apply()
{
    auto *rt = ThemeRuntime::instance();
    if (!rt)
        return;
    QGuiApplication::setPalette(paletteFor(rt->resolution().scheme == ColorScheme::Dark));
    QFont f;
    f.setFamilies({rt->fontChoice().family});
    f.setPixelSize(scaledSize(foundationNumber("type.body"), rt->textScale()));
    f.setWeight(QFont::Weight(foundationNumber("typeWeight.body")));
    QGuiApplication::setFont(f);
}
} // namespace

void installFallbackPalette()
{
    if (s_guard || QQuickStyle::name() != styleName())
        return;
    auto *rt = ThemeRuntime::instance();
    if (!rt)
        return;
    s_guard = new QObject(rt);
    QObject::connect(rt, &ThemeRuntime::schemeChanged, s_guard, apply);
    QObject::connect(rt, &ThemeRuntime::textScaleChanged, s_guard, apply);
    apply();
}

bool fallbackPaletteInstalled()
{
    return !s_guard.isNull();
}

} // namespace TuxonUI::Internal

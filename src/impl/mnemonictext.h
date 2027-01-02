// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <QObject>
#include <QString>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// MnemonicText (Tuxon.UI.impl, not API): text helpers of the style written in
// C++ so that the QML of the style stays compiled ahead of time (string
// methods of JavaScript are not compiled by qmlcachegen of Qt 6.8).
class MnemonicText : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
public:
    using QObject::QObject;

    // "&File" -> "File"; "&&" -> "&".
    Q_INVOKABLE static QString plain(const QString &text);
    // "&File" -> "<u>F</u>ile" for Text.StyledText; the rest escaped.
    Q_INVOKABLE static QString styled(const QString &text);
    // A shortcut (QKeySequence, StandardKey or string) as native text.
    Q_INVOKABLE static QString shortcut(const QVariant &sequence);
};

} // namespace TuxonUI::Internal

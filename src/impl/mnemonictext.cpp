// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "mnemonictext.h"

#include <QKeySequence>

namespace TuxonUI::Internal {

namespace {

QString convert(const QString &text, bool styled)
{
    QString out;
    out.reserve(text.size() + 8);
    bool marked = false;
    for (qsizetype i = 0; i < text.size(); ++i) {
        QChar c = text.at(i);
        bool mnemonic = false;
        if (c == u'&') {
            if (i + 1 >= text.size())
                continue;
            c = text.at(++i);
            mnemonic = c != u'&' && !marked;
        }
        const QString piece = styled ? QString(c).toHtmlEscaped() : QString(c);
        if (styled && mnemonic) {
            marked = true;
            out += QLatin1String("<u>") + piece + QLatin1String("</u>");
        } else {
            out += piece;
        }
    }
    return out;
}

} // namespace

QString MnemonicText::plain(const QString &text)
{
    return convert(text, false);
}

QString MnemonicText::styled(const QString &text)
{
    return convert(text, true);
}

QString MnemonicText::shortcut(const QVariant &sequence)
{
    if (!sequence.isValid() || sequence.isNull())
        return {};
    if (sequence.metaType().id() == QMetaType::Int)
        return QKeySequence(static_cast<QKeySequence::StandardKey>(sequence.toInt()))
            .toString(QKeySequence::NativeText);
    if (sequence.canConvert<QKeySequence>())
        return sequence.value<QKeySequence>().toString(QKeySequence::NativeText);
    return QKeySequence(sequence.toString()).toString(QKeySequence::NativeText);
}

} // namespace TuxonUI::Internal

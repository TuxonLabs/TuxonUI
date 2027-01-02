// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <QObject>
#include <QString>
#include <QVariant>
#include <QtQml/qqmlregistration.h>

namespace TuxonUI::Internal {

// ModelEntry (Tuxon.UI.impl, not API): reads a text field of a delegate's
// "model" object for the components whose model is a list of entries
// ({ title, iconName }): a JavaScript array of objects or strings, or a
// ListModel. A missing field is an empty string (QML required properties
// would fail when no entry has the field). Written in C++ so that the
// components stay compiled ahead of time.
class ModelEntry : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
public:
    using QObject::QObject;

    // The field "name" of the entry; for an entry that is a string, the
    // string itself when name is "title".
    Q_INVOKABLE static QString text(const QVariant &model, const QString &name);
};

} // namespace TuxonUI::Internal

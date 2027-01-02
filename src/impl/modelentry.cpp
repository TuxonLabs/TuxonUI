// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#include "modelentry.h"

#include <QJSValue>
#include <QVariantMap>

namespace TuxonUI::Internal {

namespace {

QString fromValue(QVariant value, const QString &name)
{
    if (value.metaType() == QMetaType::fromType<QJSValue>())
        value = value.value<QJSValue>().toVariant();
    if (value.metaType().id() == QMetaType::QString)
        return name == QLatin1String("title") ? value.toString() : QString();
    if (value.canConvert<QVariantMap>()) {
        const QVariantMap map = value.toMap();
        const auto it = map.constFind(name);
        return it == map.constEnd() ? QString() : it->toString();
    }
    if (QObject *object = value.value<QObject *>()) {
        const QVariant field = object->property(name.toUtf8().constData());
        return field.isValid() ? field.toString() : QString();
    }
    return {};
}

} // namespace

QString ModelEntry::text(const QVariant &model, const QString &name)
{
    QObject *object = model.value<QObject *>();
    if (!object)
        return fromValue(model, name);
    // ListModel and item models: one property per role.
    const QByteArray key = name.toUtf8();
    const QVariant role = object->property(key.constData());
    if (role.isValid() && !role.isNull())
        return role.toString();
    // JavaScript arrays: the entry is "modelData".
    const QVariant data = object->property("modelData");
    if (data.isValid())
        return fromValue(data, name);
    return {};
}

} // namespace TuxonUI::Internal

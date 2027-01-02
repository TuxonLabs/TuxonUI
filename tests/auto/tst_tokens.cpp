// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Token Runtime: every token matches the JSON in Light and Dark, the API is
// typed and read-only, paths mirror the JSON, and QML sees no undefined.
#include "qmltheme.h"
#include "themeruntime.h"

#include <TuxonUI/runtime.h>
#include <TuxonUI/version.h>

#include <QFile>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMetaProperty>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QtTest>

using namespace TuxonUI;
using namespace TuxonUI::Internal;

namespace {
QJsonObject load(const char *path)
{
    QFile f(QString::fromUtf8(path));
    if (!f.open(QIODevice::ReadOnly))
        qFatal("cannot open %s", path);
    return QJsonDocument::fromJson(f.readAll()).object();
}

void flatten(const QJsonObject &o, const QString &prefix, QMap<QString, QJsonValue> &out)
{
    for (auto it = o.begin(); it != o.end(); ++it) {
        const QString p = prefix.isEmpty() ? it.key() : prefix + u'.' + it.key();
        if (it->isObject())
            flatten(it->toObject(), p, out);
        else
            out.insert(p, *it);
    }
}

// Walk a QObject group tree; collect leaves and check every property.
void walk(QObject *o, const QString &prefix, QMap<QString, QVariant> &out, QStringList &problems)
{
    const QMetaObject *mo = o->metaObject();
    for (int i = mo->propertyOffset(); i < mo->propertyCount(); ++i) {
        const QMetaProperty p = mo->property(i);
        const QString path = prefix.isEmpty() ? QString::fromLatin1(p.name()) : prefix + u'.' + QLatin1String(p.name());
        if (p.isWritable())
            problems << path + QStringLiteral(" is writable");
        if (!p.isFinal())
            problems << path + QStringLiteral(" is not FINAL");
        const QVariant v = p.read(o);
        if (auto *child = v.value<QObject *>()) {
            if (!p.isConstant())
                problems << path + QStringLiteral(" group is not CONSTANT");
            walk(child, path, out, problems);
        } else {
            out.insert(path, v);
        }
    }
}

QColor fromHex(const QString &h)
{
    if (h.size() == 9) { // #AARRGGBB
        const uint argb = h.mid(1).toUInt(nullptr, 16);
        return QColor::fromRgba(argb);
    }
    return QColor::fromString(h);
}
} // namespace

class TstTokens : public QObject
{
    Q_OBJECT
private Q_SLOTS:
    void colorsMatchJsonInBothSchemes()
    {
        const QJsonObject json = load(COLOR_TOKENS);
        QmlTheme theme;
        for (const char *t : {"light", "dark"}) {
            setColorMode(qstrcmp(t, "dark") == 0 ? ColorMode::Dark : ColorMode::Light);
            QMap<QString, QJsonValue> expected;
            flatten(json[QLatin1String("themes")][QLatin1String(t)][QLatin1String("colors")].toObject(), {}, expected);
            QMap<QString, QVariant> actual;
            QStringList problems;
            walk(theme.colors(), {}, actual, problems);
            QVERIFY2(problems.isEmpty(), qPrintable(problems.join(u"; ")));
            QCOMPARE(actual.size(), 44);
            QCOMPARE(QStringList(actual.keys()), QStringList(expected.keys()));
            for (auto it = expected.begin(); it != expected.end(); ++it) {
                const QColor want = fromHex(it->toString());
                const QColor got = actual.value(it.key()).value<QColor>();
                QVERIFY2(actual.value(it.key()).metaType() == QMetaType::fromType<QColor>(), qPrintable(it.key()));
                QVERIFY2(got.rgba() == want.rgba(), qPrintable(QStringLiteral("%1 %2: %3 != %4").arg(QLatin1String(t),
                    it.key(), got.name(QColor::HexArgb), want.name(QColor::HexArgb))));
            }
        }
        setColorMode(ColorMode::System);
    }
    void foundationMatchesJson()
    {
        const QJsonObject json = load(FOUNDATION_TOKENS);
        QMap<QString, QJsonValue> expected;
        flatten(json[QLatin1String("foundation")].toObject(), {}, expected);
        QmlTheme theme;
        QMap<QString, QVariant> actual;
        QStringList problems;
        walk(theme.foundation(), {}, actual, problems);
        QVERIFY2(problems.isEmpty(), qPrintable(problems.join(u"; ")));
        QCOMPARE(actual.size(), 34);
        QCOMPARE(QStringList(actual.keys()), QStringList(expected.keys()));
        for (auto it = expected.begin(); it != expected.end(); ++it) {
            const QVariant got = actual.value(it.key());
            if (it->isString()) {
                QCOMPARE(got.metaType(), QMetaType::fromType<QString>());
                QCOMPARE(got.toString(), it->toString());
            } else {
                QCOMPARE(got.metaType(), QMetaType::fromType<int>());
                QCOMPARE(got.toInt(), it->toInt());
            }
        }
    }
    void versions()
    {
        QCOMPARE(colorTokensVersion(), QStringLiteral("1.4.0"));
        QCOMPARE(foundationTokensVersion(), QStringLiteral("1.0.0"));
        QCOMPARE(libraryVersion(), QStringLiteral(TUXONUI_VERSION_STRING));
    }
    void qmlPathsAndNoUndefined()
    {
        // Every path, read from QML, is defined; border.default works.
        const QJsonObject json = load(COLOR_TOKENS);
        QMap<QString, QJsonValue> colors, foundation;
        flatten(json[QLatin1String("themes")][QLatin1String("light")][QLatin1String("colors")].toObject(), {}, colors);
        flatten(load(FOUNDATION_TOKENS)[QLatin1String("foundation")].toObject(), {}, foundation);
        QStringList checks;
        for (const QString &k : colors.keys())
            checks << QStringLiteral("Theme.colors.%1 !== undefined").arg(k);
        for (const QString &k : foundation.keys())
            checks << QStringLiteral("Theme.foundation.%1 !== undefined").arg(k);
        QQmlEngine engine;
        QQmlComponent c(&engine);
        c.setData(QStringLiteral("import QtQuick\nimport Tuxon.UI\nQtObject {\n"
                                 "  property bool ok: %1\n"
                                 "  property color border: Theme.colors.border.default\n"
                                 "  property int gap: Theme.foundation.focus.gap\n}").arg(checks.join(u" && ")).toUtf8(),
                  QUrl());
        std::unique_ptr<QObject> o(c.create());
        QVERIFY2(o, qPrintable(c.errorString()));
        QVERIFY(o->property("ok").toBool());
        QCOMPARE(o->property("gap").toInt(), 2);
        QVERIFY(o->property("border").value<QColor>().isValid());
    }
    void qmlWriteIsATypeError_data()
    {
        QTest::addColumn<QString>("statement");
        QTest::newRow("colour") << "Theme.colors.border.default = \"red\"";
        QTest::newRow("group") << "Theme.colors.border = null";
        QTest::newRow("foundation") << "Theme.foundation.space.md = 3";
        QTest::newRow("family") << "Theme.foundation.type.family = \"Arial\"";
    }
    void qmlWriteIsATypeError()
    {
        QFETCH(QString, statement);
        QQmlEngine engine;
        QQmlComponent c(&engine);
        c.setData(QStringLiteral("import QtQml\nimport Tuxon.UI\nQtObject {\n property string error\n"
                                 " Component.onCompleted: { try { %1 } catch (e) { error = String(e) } }\n}")
                      .arg(statement).toUtf8(), QUrl());
        std::unique_ptr<QObject> o(c.create());
        QVERIFY2(o, qPrintable(c.errorString()));
        QVERIFY2(o->property("error").toString().contains(u"TypeError"), qPrintable(o->property("error").toString()));
        QCOMPARE(Theme_space_md(), 12);
    }

private:
    static int Theme_space_md()
    {
        QmlTheme t;
        return t.foundation()->space_()->md_();
    }
};

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    TstTokens t;
    return QTest::qExec(&t, argc, argv);
}

#include "tst_tokens.moc"

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Accessibility of the Tuxon.UI.Style controls as assistive technology sees
// it (QAccessibleInterface, the source of AT-SPI): roles, names, states.
#include <TuxonUI/runtime.h>

#include <QAccessible>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QtTest>

class TstStyleAccessible : public QObject
{
    Q_OBJECT
private:
    QQmlEngine *m_engine = nullptr;
    QQuickWindow *m_window = nullptr;
    QQuickItem *m_root = nullptr;

    QAccessibleInterface *iface(const char *name)
    {
        auto *item = m_root->findChild<QQuickItem *>(QString::fromLatin1(name));
        return item ? QAccessible::queryAccessibleInterface(item) : nullptr;
    }

private Q_SLOTS:
    void initTestCase()
    {
        QVERIFY(TuxonUI::initializeStyle());
        m_engine = new QQmlEngine(this);
        QQmlComponent component(m_engine);
        component.setData(R"(
import QtQuick
import QtQuick.Controls
Column {
    Label { objectName: "label"; text: "Etykieta" }
    Button { objectName: "button"; text: "Zapisz" }
    Button { objectName: "disabled"; text: "Nieaktywny"; enabled: false }
    Button { objectName: "toggle"; text: "Przełącz"; checkable: true; checked: true }
    ToolButton { objectName: "tool"; icon.name: "edit-find-symbolic"; text: "Szukaj"; display: AbstractButton.IconOnly }
    TextField { objectName: "field"; placeholderText: "Nazwa pliku" }
    ItemDelegate { objectName: "delegate"; text: "Dokumenty"; highlighted: true }
    ScrollBar { objectName: "bar"; orientation: Qt.Vertical; size: 0.5; height: 100 }
}
)", QUrl::fromLocalFile(QDir::currentPath() + QStringLiteral("/access.qml")));
        QObject *obj = component.create();
        QVERIFY2(obj, qPrintable(component.errorString()));
        m_root = qobject_cast<QQuickItem *>(obj);
        m_window = new QQuickWindow;
        m_root->setParentItem(m_window->contentItem());
        m_window->resize(400, 600);
        m_window->show();
        QVERIFY(QTest::qWaitForWindowExposed(m_window));
        // As when a screen reader starts: controls set up their Accessible
        // attached objects (QAccessible::setActive notifies the controls).
        QAccessible::setActive(true);
        // The style gives buttons and rows their text as accessible name
        // also when accessibility is activated after the controls exist.
    }
    void cleanupTestCase()
    {
        delete m_window;
        QAccessible::setActive(false);
    }

    void roles_data()
    {
        QTest::addColumn<QByteArray>("object");
        QTest::addColumn<int>("role");
        QTest::addColumn<QString>("name");
        QTest::newRow("Label") << QByteArray("label") << int(QAccessible::StaticText) << QStringLiteral("Etykieta");
        QTest::newRow("Button") << QByteArray("button") << int(QAccessible::Button) << QStringLiteral("Zapisz");
        QTest::newRow("ToolButton icon only") << QByteArray("tool") << int(QAccessible::Button) << QStringLiteral("Szukaj");
        QTest::newRow("TextField") << QByteArray("field") << int(QAccessible::EditableText) << QString();
        QTest::newRow("ItemDelegate") << QByteArray("delegate") << int(QAccessible::ListItem) << QStringLiteral("Dokumenty");
        QTest::newRow("ScrollBar") << QByteArray("bar") << int(QAccessible::ScrollBar) << QString();
    }
    void roles()
    {
        QFETCH(QByteArray, object);
        QFETCH(int, role);
        QFETCH(QString, name);
        QAccessibleInterface *a = iface(object.constData());
        QVERIFY2(a, object.constData());
        QCOMPARE(int(a->role()), role);
        if (!name.isEmpty())
            QCOMPARE(a->text(QAccessible::Name), name);
    }

    void states()
    {
        QVERIFY(iface("disabled")->state().disabled);
        QVERIFY(!iface("button")->state().disabled);
        QVERIFY(iface("button")->state().focusable);
        QVERIFY(iface("toggle")->state().checkable);
        QVERIFY(iface("toggle")->state().checked);
        QVERIFY(iface("field")->state().editable);
    }

    // Style decorations (background, focus ring, icon) add no accessible children.
    void noDecorationChildren()
    {
        for (const char *name : {"button", "tool", "delegate"}) {
            QAccessibleInterface *a = iface(name);
            QVERIFY(a);
            QCOMPARE(a->childCount(), 0);
        }
    }
};

QTEST_MAIN(TstStyleAccessible)
#include "tst_style_accessible.moc"

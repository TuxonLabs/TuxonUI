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
import Tuxon.UI.Components
Column {
    Label { objectName: "label"; text: "Etykieta" }
    Button { objectName: "button"; text: "Zapisz" }
    Button { objectName: "disabled"; text: "Nieaktywny"; enabled: false }
    Button { objectName: "toggle"; text: "Przełącz"; checkable: true; checked: true }
    ToolButton { objectName: "tool"; icon.name: "edit-find-symbolic"; text: "Szukaj"; display: AbstractButton.IconOnly }
    TextField { objectName: "field"; placeholderText: "Nazwa pliku" }
    ItemDelegate { objectName: "delegate"; text: "Dokumenty"; highlighted: true }
    ScrollBar { objectName: "bar"; orientation: Qt.Vertical; size: 0.5; height: 100 }
    CheckBox { objectName: "check"; text: "Powiadomienia"; checked: true }
    CheckBox { objectName: "tristate"; text: "Wszystkie"; tristate: true; checkState: Qt.PartiallyChecked }
    Switch { objectName: "switch"; text: "Wi-Fi" }
    Slider { objectName: "slider"; from: 0; to: 100; value: 40; Accessible.name: "Głośność" }
    ComboBox { objectName: "combo"; model: ["Pierwsza", "Druga"]; Accessible.name: "Wybór" }
    ProgressBar { objectName: "progress"; from: 0; to: 100; value: 30; Accessible.name: "Pobieranie" }
    BusyIndicator { objectName: "busy"; Accessible.name: "Wczytywanie" }
    Card { objectName: "card"; title: "Karta" }
    PageHeader { objectName: "header"; title: "Strona" }
    NavigationItem { objectName: "nav"; text: "Pliki"; current: true }
    SearchField { objectName: "search"; placeholderText: "Szukaj" }
    SegmentedControl { objectName: "segmented"; model: ["Dzień", "Tydzień"]; Accessible.name: "Okres" }
    InfoBanner { objectName: "banner"; type: InfoBanner.Error; title: "Błąd"; text: "Brak sieci" }
    InfoBanner { objectName: "info"; type: InfoBanner.Info; text: "Nowa wersja" }
    StatusIndicator { objectName: "status"; type: StatusIndicator.Success; text: "Działa" }
    LoadingState { objectName: "loading"; text: "Wczytywanie danych" }
}
)", QUrl::fromLocalFile(QDir::currentPath() + QStringLiteral("/access.qml")));
        QObject *obj = component.create();
        QVERIFY2(obj, qPrintable(component.errorString()));
        m_root = qobject_cast<QQuickItem *>(obj);
        m_window = new QQuickWindow;
        m_root->setParentItem(m_window->contentItem());
        m_window->resize(600, 1600);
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
        // P1 (M55.4)
        QTest::newRow("CheckBox") << QByteArray("check") << int(QAccessible::CheckBox) << QStringLiteral("Powiadomienia");
        // Templates report a switch as a check box (checkable, checked state).
        QTest::newRow("Switch") << QByteArray("switch") << int(QAccessible::CheckBox) << QStringLiteral("Wi-Fi");
        QTest::newRow("Slider") << QByteArray("slider") << int(QAccessible::Slider) << QStringLiteral("Głośność");
        QTest::newRow("ComboBox") << QByteArray("combo") << int(QAccessible::ComboBox) << QStringLiteral("Wybór");
        QTest::newRow("ProgressBar") << QByteArray("progress") << int(QAccessible::ProgressBar) << QStringLiteral("Pobieranie");
        QTest::newRow("BusyIndicator") << QByteArray("busy") << int(QAccessible::Animation) << QStringLiteral("Wczytywanie");
        QTest::newRow("NavigationItem") << QByteArray("nav") << int(QAccessible::PageTab) << QStringLiteral("Pliki");
        QTest::newRow("SearchField") << QByteArray("search") << int(QAccessible::EditableText) << QStringLiteral("Szukaj");
        QTest::newRow("SegmentedControl") << QByteArray("segmented") << int(QAccessible::Grouping) << QStringLiteral("Okres");
        QTest::newRow("InfoBanner error") << QByteArray("banner") << int(QAccessible::AlertMessage) << QStringLiteral("Błąd. Brak sieci");
        QTest::newRow("InfoBanner info") << QByteArray("info") << int(QAccessible::StaticText) << QStringLiteral("Nowa wersja");
        QTest::newRow("StatusIndicator") << QByteArray("status") << int(QAccessible::StaticText) << QStringLiteral("Działa");
        QTest::newRow("LoadingState") << QByteArray("loading") << int(QAccessible::StaticText) << QStringLiteral("Wczytywanie danych");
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
        // P1
        QVERIFY(iface("check")->state().checkable);
        QVERIFY(iface("check")->state().checked);
        QVERIFY(iface("tristate")->state().checkStateMixed);
        QVERIFY(iface("switch")->state().checkable);
        QVERIFY(!iface("switch")->state().checked);
        QVERIFY(iface("nav")->state().selected);
    }

    // Values through the value interface (Slider, ProgressBar).
    void values()
    {
        QAccessibleValueInterface *slider = iface("slider")->valueInterface();
        QVERIFY(slider);
        QCOMPARE(slider->currentValue().toDouble(), 40.0);
        // The range (from, to) is not exposed by the value interface of Qt
        // Quick 6.8 (it reads maximumValue/minimumValue properties): a Qt
        // limitation, documented in COMPONENTS-P1.md.
        // Qt Quick 6.8 gives a ProgressBar no value interface: the value is
        // not reported to assistive technology (documented in COMPONENTS-P1.md).
        QAccessibleValueInterface *progress = iface("progress")->valueInterface();
        QEXPECT_FAIL("", "Qt 6.8: no value interface for ProgressBar", Continue);
        QVERIFY(progress);
    }

    // Headings: the title of a Card and of a PageHeader.
    void headings()
    {
        for (const char *name : {"card", "header"}) {
            auto *item = m_root->findChild<QQuickItem *>(QString::fromLatin1(name));
            QVERIFY(item);
            bool found = false;
            const auto children = item->findChildren<QQuickItem *>();
            for (QQuickItem *child : children) {
                QAccessibleInterface *a = QAccessible::queryAccessibleInterface(child);
                if (a && a->role() == QAccessible::Heading) {
                    found = true;
                    break;
                }
            }
            QVERIFY2(found, name);
        }
    }

    static void visualDescendants(QQuickItem *item, QList<QQuickItem *> &out)
    {
        for (QQuickItem *child : item->childItems()) {
            out.append(child);
            visualDescendants(child, out);
        }
    }

    // Segments of a SegmentedControl: radio buttons with their checked state.
    void segments()
    {
        auto *control = m_root->findChild<QQuickItem *>(QStringLiteral("segmented"));
        QVERIFY(control);
        int radios = 0, checked = 0;
        QList<QQuickItem *> children;
        visualDescendants(control, children);
        for (QQuickItem *child : children) {
            QAccessibleInterface *a = QAccessible::queryAccessibleInterface(child);
            if (a && a->role() == QAccessible::RadioButton) {
                ++radios;
                if (a->state().checked)
                    ++checked;
            }
        }
        QCOMPARE(radios, 2);
        QCOMPARE(checked, 1);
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

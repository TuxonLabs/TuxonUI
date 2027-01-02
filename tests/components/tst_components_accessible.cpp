// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
// Accessibility behaviour of Tuxon.UI.Components as assistive technology
// receives it (QAccessible events and actions, the source of AT-SPI):
// InfoBanner announcements and NavigationSidebar activation.
#include <TuxonUI/runtime.h>

#include <QAccessible>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQmlProperty>
#include <QQuickItem>
#include <QQuickWindow>
#include <QSignalSpy>
#include <QtTest>

namespace {
struct Announcement
{
    QObject *object;
    QString message;
    QAccessible::AnnouncementPoliteness politeness;
};
QList<Announcement> g_announcements;
int g_otherEvents = 0;

void recordUpdate(QAccessibleEvent *event)
{
    if (event->type() == QAccessible::Announcement) {
        auto *a = static_cast<QAccessibleAnnouncementEvent *>(event);
        g_announcements.append({ a->object(), a->message(), a->politeness() });
    } else {
        ++g_otherEvents;
    }
}
} // namespace

class TstComponentsAccessible : public QObject
{
    Q_OBJECT
private:
    QQmlEngine *m_engine = nullptr;
    QQuickWindow *m_window = nullptr;
    QQuickItem *m_root = nullptr;

    QQuickItem *item(const char *name)
    {
        return m_root->findChild<QQuickItem *>(QString::fromLatin1(name));
    }
    // Lets queued calls (Qt.callLater) and bindings settle.
    static void settle()
    {
        for (int i = 0; i < 5; ++i) {
            QCoreApplication::processEvents();
            QCoreApplication::sendPostedEvents(nullptr, QEvent::DeferredDelete);
            QTest::qWait(10);
        }
    }
    QList<Announcement> announcementsFor(QObject *o) const
    {
        QList<Announcement> out;
        for (const Announcement &a : g_announcements)
            if (a.object == o)
                out.append(a);
        return out;
    }
    QAccessibleInterface *sidebarEntry(QQuickItem *sidebar, int index)
    {
        QAccessibleInterface *list = QAccessible::queryAccessibleInterface(sidebar);
        if (!list)
            return nullptr;
        // Depth-first search for the index-th page tab of the sidebar.
        int seen = 0;
        std::function<QAccessibleInterface *(QAccessibleInterface *)> find =
            [&](QAccessibleInterface *node) -> QAccessibleInterface * {
            for (int i = 0; i < node->childCount(); ++i) {
                QAccessibleInterface *c = node->child(i);
                if (!c)
                    continue;
                if (c->role() == QAccessible::PageTab && !c->state().invisible) {
                    if (seen++ == index)
                        return c;
                    continue;
                }
                if (QAccessibleInterface *r = find(c))
                    return r;
            }
            return nullptr;
        };
        return find(list);
    }

private Q_SLOTS:
    void initTestCase()
    {
        QVERIFY(TuxonUI::initializeStyle());
        QAccessible::installUpdateHandler(recordUpdate);
        QAccessible::setActive(true);
        m_engine = new QQmlEngine(this);
        QQmlComponent component(m_engine);
        component.setData(R"(
import QtQuick
import QtQuick.Controls
import Tuxon.UI
import Tuxon.UI.Components
Column {
    function setDark(dark) { Theme.mode = dark ? Theme.Mode.Dark : Theme.Mode.Light }
    function setTextScale(s) { Theme.textScale = s }
    function setBoth(banner, t, x) { banner.title = t; banner.text = x }
    width: 600
    InfoBanner { objectName: "warning"; width: parent.width; type: InfoBanner.Warning; title: "Kopia zapasowa"; text: "Brak miejsca" }
    InfoBanner { objectName: "error"; width: parent.width; type: InfoBanner.Error; title: "Błąd"; text: "Brak sieci" }
    InfoBanner { objectName: "info"; width: parent.width; type: InfoBanner.Info; text: "Nowa wersja" }
    InfoBanner { objectName: "success"; width: parent.width; type: InfoBanner.Success; text: "Zapisano" }
    InfoBanner { objectName: "hidden"; width: parent.width; type: InfoBanner.Warning; text: "Ukryty"; visible: false }
    Item {
        objectName: "hiddenParent"; width: parent.width; height: 60; visible: false
        InfoBanner { objectName: "nested"; width: parent.width; type: InfoBanner.Error; text: "W ukrytym rodzicu" }
    }
    Button { objectName: "focusButton"; text: "Fokus" }
    NavigationSidebar {
        objectName: "sidebar"; height: 300; width: 240; title: "Nawigacja"; currentIndex: 1
        model: [{ title: "Pliki", iconName: "" }, { title: "Sieć", iconName: "" }, { title: "Dźwięk", iconName: "" }]
    }
}
)", QUrl::fromLocalFile(QDir::currentPath() + QStringLiteral("/components-access.qml")));
        QObject *obj = component.create();
        QVERIFY2(obj, qPrintable(component.errorString()));
        m_root = qobject_cast<QQuickItem *>(obj);
        m_window = new QQuickWindow;
        m_root->setParentItem(m_window->contentItem());
        m_window->resize(640, 1000);
        // Nothing is announced before the window is shown.
        settle();
        QCOMPARE(g_announcements.size(), 0);
        m_window->show();
        QVERIFY(QTest::qWaitForWindowExposed(m_window));
        settle();
    }
    void cleanupTestCase()
    {
        delete m_window;
        QAccessible::installUpdateHandler(nullptr);
        QAccessible::setActive(false);
    }

    // --- InfoBanner (Q-05) ----------------------------------------------------
    void banner_announcedOnAppearance()
    {
        const auto w = announcementsFor(item("warning"));
        QCOMPARE(w.size(), 1);
        QCOMPARE(w.first().message, QStringLiteral("Kopia zapasowa. Brak miejsca"));
        QCOMPARE(w.first().politeness, QAccessible::AnnouncementPoliteness::Polite);
        const auto e = announcementsFor(item("error"));
        QCOMPARE(e.size(), 1);
        QCOMPARE(e.first().message, QStringLiteral("Błąd. Brak sieci"));
        QCOMPARE(e.first().politeness, QAccessible::AnnouncementPoliteness::Assertive);
    }
    void banner_infoAndSuccessNotAnnounced()
    {
        QCOMPARE(announcementsFor(item("info")).size(), 0);
        QCOMPARE(announcementsFor(item("success")).size(), 0);
    }
    void banner_hiddenNotAnnounced()
    {
        QCOMPARE(announcementsFor(item("hidden")).size(), 0);
        QCOMPARE(announcementsFor(item("nested")).size(), 0);
    }
    void banner_noRepeatOnThemeScaleLayout()
    {
        const qsizetype before = g_announcements.size();
        QMetaObject::invokeMethod(m_root, "setDark", Q_ARG(QVariant, true));
        settle();
        QMetaObject::invokeMethod(m_root, "setTextScale", Q_ARG(QVariant, 2.0));
        settle();
        item("warning")->setWidth(300);
        m_window->resize(500, 900);
        settle();
        QMetaObject::invokeMethod(m_root, "setTextScale", Q_ARG(QVariant, 1.0));
        QMetaObject::invokeMethod(m_root, "setDark", Q_ARG(QVariant, false));
        item("warning")->setWidth(600);
        settle();
        QCOMPARE(g_announcements.size(), before);
    }
    void banner_announcedWhenShown()
    {
        QQuickItem *hidden = item("hidden");
        hidden->setVisible(true);
        settle();
        QCOMPARE(announcementsFor(hidden).size(), 1);
        QCOMPARE(announcementsFor(hidden).first().message, QStringLiteral("Ukryty"));
        // Shown by its parent.
        item("hiddenParent")->setVisible(true);
        settle();
        QCOMPARE(announcementsFor(item("nested")).size(), 1);
        // Hidden and shown again: a new appearance.
        hidden->setVisible(false);
        settle();
        QCOMPARE(announcementsFor(hidden).size(), 1);
        hidden->setVisible(true);
        settle();
        QCOMPARE(announcementsFor(hidden).size(), 2);
    }
    void banner_messageChangeAnnouncedOnce()
    {
        QQuickItem *w = item("warning");
        const qsizetype before = announcementsFor(w).size();
        // Title and text changed together: one announcement of the result.
        QMetaObject::invokeMethod(m_root, "setBoth", Q_ARG(QVariant, QVariant::fromValue<QObject *>(w)),
                                  Q_ARG(QVariant, QStringLiteral("Dysk")), Q_ARG(QVariant, QStringLiteral("Mało miejsca")));
        settle();
        auto list = announcementsFor(w);
        QCOMPARE(list.size(), before + 1);
        QCOMPARE(list.last().message, QStringLiteral("Dysk. Mało miejsca"));
        // The same message set again: nothing.
        QMetaObject::invokeMethod(m_root, "setBoth", Q_ARG(QVariant, QVariant::fromValue<QObject *>(w)),
                                  Q_ARG(QVariant, QStringLiteral("Dysk")), Q_ARG(QVariant, QStringLiteral("Mało miejsca")));
        settle();
        QCOMPARE(announcementsFor(w).size(), before + 1);
        // Warning becomes Error: announced with the assertive level.
        QQmlProperty(w, QStringLiteral("type")).write(3);
        settle();
        list = announcementsFor(w);
        QCOMPARE(list.size(), before + 2);
        QCOMPARE(list.last().politeness, QAccessible::AnnouncementPoliteness::Assertive);
        // Becoming Info announces nothing.
        QQmlProperty(w, QStringLiteral("type")).write(0);
        settle();
        QCOMPARE(announcementsFor(w).size(), before + 2);
    }
    void banner_focusUnchanged()
    {
        QQuickItem *button = item("focusButton");
        button->forceActiveFocus();
        settle();
        QCOMPARE(m_window->activeFocusItem(), button);
        QQuickItem *hidden = item("hidden");
        hidden->setVisible(false);
        settle();
        const qsizetype before = announcementsFor(hidden).size();
        hidden->setVisible(true);
        settle();
        QCOMPARE(announcementsFor(hidden).size(), before + 1);
        QCOMPARE(m_window->activeFocusItem(), button);
    }

    // --- NavigationSidebar (M55.5-Q-01) ---------------------------------------
    void sidebar_pressActionActivates()
    {
        QQuickItem *sidebar = item("sidebar");
        QQuickItem *button = item("focusButton");
        button->forceActiveFocus();
        settle();
        QSignalSpy activated(sidebar, SIGNAL(activated(int)));
        QAccessibleInterface *entry = sidebarEntry(sidebar, 2);
        QVERIFY(entry);
        QCOMPARE(entry->text(QAccessible::Name), QStringLiteral("Dźwięk"));
        QAccessibleActionInterface *actions = entry->actionInterface();
        QVERIFY(actions);
        QVERIFY2(actions->actionNames().contains(QAccessibleActionInterface::pressAction()),
                 qPrintable(actions->actionNames().join(u',')));
        actions->doAction(QAccessibleActionInterface::pressAction());
        settle();
        QCOMPARE(activated.size(), 1);
        QCOMPARE(activated.first().first().toInt(), 2);
        QCOMPARE(sidebar->property("currentIndex").toInt(), 2);
        // Selection is reported on the new entry only.
        QVERIFY(sidebarEntry(sidebar, 2)->state().selected);
        QVERIFY(!sidebarEntry(sidebar, 1)->state().selected);
        // Focus stays where the user left it.
        QCOMPARE(m_window->activeFocusItem(), button);
    }
    void sidebar_pressActionSameAsKeyboard()
    {
        QQuickItem *sidebar = item("sidebar");
        QSignalSpy activated(sidebar, SIGNAL(activated(int)));
        sidebar->forceActiveFocus();
        QTest::keyClick(m_window, Qt::Key_Home);
        QTest::keyClick(m_window, Qt::Key_Return);
        settle();
        QCOMPARE(activated.size(), 1);
        QCOMPARE(activated.first().first().toInt(), 0);
        sidebarEntry(sidebar, 1)->actionInterface()->doAction(QAccessibleActionInterface::pressAction());
        settle();
        QCOMPARE(activated.size(), 2);
        QCOMPARE(activated.last().first().toInt(), 1);
        QCOMPARE(sidebar->property("currentIndex").toInt(), 1);
        QVERIFY(sidebar->hasActiveFocus());
    }
    void sidebar_disabledIgnoresPressAction()
    {
        QQuickItem *sidebar = item("sidebar");
        sidebar->setEnabled(false);
        settle();
        QSignalSpy activated(sidebar, SIGNAL(activated(int)));
        QAccessibleInterface *entry = sidebarEntry(sidebar, 0);
        QVERIFY(entry);
        QVERIFY(entry->state().disabled);
        entry->actionInterface()->doAction(QAccessibleActionInterface::pressAction());
        settle();
        QCOMPARE(activated.size(), 0);
        QCOMPARE(sidebar->property("currentIndex").toInt(), 1);
        sidebar->setEnabled(true);
        settle();
    }
};

QTEST_MAIN(TstComponentsAccessible)
#include "tst_components_accessible.moc"

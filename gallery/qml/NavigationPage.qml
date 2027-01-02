// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Components

// Navigation and windows (P1-B): Dialog, Menu, Card, PageHeader, Section,
// NavigationItem, NavigationSidebar, SearchField and SegmentedControl. The
// state → token maps are in docs/design-language/components/COMPONENTS-P1.md.
GalleryPage {
    id: page

    description: qsTr("Powierzchnie, okna i nawigacja P1. Okno modalne przyciemnia treść kolorem surface.scrim (Color System 1.4); menu i listy nie przyciemniają. Mapy stan → token: COMPONENTS-P1.md.")

    GallerySection {
        title: "Dialog"
        description: qsTr("Po otwarciu fokus trafia na bezpieczny przycisk (Anuluj, Nie, Zamknij), chyba że treść ustawia go na polu. Escape odrzuca okno; kliknięcie poza oknem go nie zamyka.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.sm
            Button { text: qsTr("Potwierdzenie"); onClicked: confirmDialog.open() }
            Button { text: qsTr("Usuwanie"); onClicked: deleteDialog.open() }
            Button { text: qsTr("Pole w oknie"); onClicked: renameDialog.open() }
            Button { text: qsTr("Okno niemodalne"); onClicked: modelessDialog.open() }
        }
        Label {
            id: dialogResult
            Layout.fillWidth: true
            color: Theme.colors.text.secondary
            text: qsTr("Wynik: —")
        }
    }

    GallerySection {
        title: "Menu"
        description: qsTr("Podkreślona litera aktywuje pozycję otwartego menu. Strzałki przesuwają wskazanie, → otwiera podmenu, ← je zamyka. Skrót klawiszowy ma kolor text.secondary.")
        RowLayout {
            spacing: Theme.foundation.space.sm
            Button {
                id: menuButton
                text: qsTr("Plik")
                onClicked: fileMenu.popup(menuButton, 0, menuButton.height + Theme.foundation.space.xs)
            }
            Label {
                id: menuResult
                color: Theme.colors.text.secondary
                text: qsTr("Wybrano: —")
            }
        }
    }

    GallerySection {
        title: qsTr("Card, PageHeader, Section")
        description: qsTr("Karta grupuje treść na powierzchni bazowej (bez obramowania, głębia kolorem). Nagłówek strony ma rolę title, nagłówek sekcji — heading.")
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: layoutDemo.implicitHeight + 2 * Theme.foundation.space.lg
            color: Theme.colors.background.primary
            radius: Theme.foundation.radius.card
            ColumnLayout {
                id: layoutDemo
                x: Theme.foundation.space.lg
                y: Theme.foundation.space.lg
                width: parent.width - 2 * Theme.foundation.space.lg
                spacing: Theme.foundation.space.lg
                PageHeader {
                    Layout.fillWidth: true
                    title: qsTr("Kopie zapasowe")
                    subtitle: qsTr("Ostatnia kopia: dzisiaj, 08:15")
                    Button { text: qsTr("Utwórz kopię"); highlighted: true }
                    ToolButton { text: qsTr("Więcej"); icon.name: "view-more-symbolic"; display: AbstractButton.IconOnly }
                }
                Section {
                    Layout.fillWidth: true
                    title: qsTr("Harmonogram")
                    description: qsTr("Sekcja nie ma własnej powierzchni.")
                    Flow {
                        Layout.fillWidth: true
                        spacing: Theme.foundation.space.md
                        Card {
                            width: 260
                            title: qsTr("Dziennie")
                            description: qsTr("Kopia przyrostowa o 02:00")
                            Switch { text: qsTr("Włączona"); checked: true }
                        }
                        Card {
                            width: 260
                            title: qsTr("Co tydzień")
                            description: qsTr("Pełna kopia w niedzielę; długi opis zawija się w wierszach karty.")
                            Button { text: qsTr("Zmień") }
                        }
                    }
                }
            }
        }
    }

    GallerySection {
        title: qsTr("NavigationSidebar, NavigationItem")
        description: qsTr("Pasek jest jednym przystankiem Tab: strzałki, Home i End przesuwają wskazanie, Enter lub Spacja przechodzi do pozycji. Tryb kompaktowy pokazuje tylko ikony; nazwa jest w dymku i w nazwie dostępności.")
        Switch {
            id: compactSwitch
            text: qsTr("Tryb kompaktowy")
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 260
            spacing: 0
            NavigationSidebar {
                id: demoSidebar
                Layout.fillHeight: true
                title: qsTr("Poczta")
                compact: compactSwitch.checked
                currentIndex: 0
                model: [
                    { title: qsTr("Odebrane"), iconName: "mail-unread-symbolic" },
                    { title: qsTr("Wysłane"), iconName: "mail-send-symbolic" },
                    { title: qsTr("Szkice"), iconName: "document-edit-symbolic" },
                    { title: qsTr("Kosz"), iconName: "user-trash-symbolic" },
                    { title: qsTr("Archiwum z bardzo długą nazwą"), iconName: "folder-symbolic" }
                ]
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Theme.colors.background.primary
                Label {
                    anchors.centerIn: parent
                    text: qsTr("Bieżąca pozycja: %1").arg(demoSidebar.currentIndex + 1)
                }
            }
        }
    }

    GallerySection {
        title: "SearchField"
        description: qsTr("Escape czyści pole; strzałka w dół przenosi do wyników. Przycisk wyczyszczenia pojawia się, gdy pole ma tekst.")
        SearchField {
            id: search
            Layout.preferredWidth: 320
            placeholderText: qsTr("Szukaj kolorów")
            clearButtonText: qsTr("Wyczyść")
            onMoveToResults: results.forceActiveFocus(Qt.TabFocusReason)
        }
        ListView {
            id: results
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            interactive: false
            keyNavigationEnabled: true
            model: ["accent.primary", "accent.hover", "border.control", "surface.scrim", "text.secondary"]
                .filter(name => name.indexOf(search.text.toLowerCase()) >= 0)
            delegate: ItemDelegate {
                required property string modelData
                required property int index
                width: ListView.view.width
                text: modelData
                highlighted: ListView.isCurrentItem && results.activeFocus
            }
        }
    }

    GallerySection {
        title: "SegmentedControl"
        description: qsTr("Jeden przystanek Tab; strzałki (lustrzane w układzie od prawej do lewej), Home i End zmieniają wybór od razu.")
        SegmentedControl {
            id: period
            model: [qsTr("Dzień"), qsTr("Tydzień"), qsTr("Miesiąc"), qsTr("Rok")]
            currentIndex: 1
        }
        SegmentedControl {
            model: [
                { title: qsTr("Lista"), iconName: "view-list-symbolic" },
                { title: qsTr("Siatka"), iconName: "view-grid-symbolic" }
            ]
        }
        SegmentedControl {
            enabled: false
            model: [qsTr("Nieaktywny"), qsTr("wybór")]
        }
        Label {
            color: Theme.colors.text.secondary
            text: qsTr("Okres: %1").arg(period.model[period.currentIndex])
        }
    }

    Menu {
        id: fileMenu
        Action { text: qsTr("&Nowy"); shortcut: "Ctrl+N"; onTriggered: menuResult.text = qsTr("Wybrano: Nowy") }
        Action { text: qsTr("&Otwórz…"); shortcut: "Ctrl+O"; onTriggered: menuResult.text = qsTr("Wybrano: Otwórz") }
        MenuSeparator {}
        MenuItem { text: qsTr("Pokaż &pasek boczny"); checkable: true; checked: true }
        Menu {
            title: qsTr("&Eksportuj")
            Action { text: "PDF"; onTriggered: menuResult.text = qsTr("Wybrano: PDF") }
            Action { text: "PNG"; onTriggered: menuResult.text = qsTr("Wybrano: PNG") }
        }
        MenuItem { text: qsTr("Drukuj"); enabled: false }
        MenuSeparator {}
        Action { text: qsTr("&Zamknij && wyjdź"); shortcut: "Ctrl+Q"; onTriggered: menuResult.text = qsTr("Wybrano: Zamknij") }
    }

    // The dialogs are shown on Overlay.overlay; their holder is not laid out
    // (an invisible item takes no place in the page layout).
    Item {
        visible: false

        Dialog {
            id: confirmDialog
            parent: Overlay.overlay
            anchors.centerIn: parent
            width: Math.min(440, parent.width - 2 * Theme.foundation.space.xl)
            modal: true
            title: qsTr("Zastosować zmiany?")
            standardButtons: Dialog.Ok | Dialog.Cancel
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: qsTr("Nowy wygląd obejmie wszystkie okna. Możesz go zmienić w każdej chwili.")
            }
            onAccepted: dialogResult.text = qsTr("Wynik: zatwierdzono")
            onRejected: dialogResult.text = qsTr("Wynik: odrzucono")
        }
        Dialog {
            id: deleteDialog
            parent: Overlay.overlay
            anchors.centerIn: parent
            width: Math.min(440, parent.width - 2 * Theme.foundation.space.xl)
            modal: true
            title: qsTr("Usunąć „Raport żółwia.odt”?")
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: qsTr("Plik zostanie usunięty trwale. Tej operacji nie można cofnąć.")
            }
            footer: DialogButtonBox {
                Button { text: qsTr("Usuń"); DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole }
                Button { text: qsTr("Anuluj"); DialogButtonBox.buttonRole: DialogButtonBox.RejectRole }
            }
            // A DestructiveRole button emits discarded(), then the dialog closes.
            property bool deleted: false
            onDiscarded: deleted = true
            onClosed: {
                dialogResult.text = deleted ? qsTr("Wynik: usunięto") : qsTr("Wynik: anulowano")
                deleted = false
            }
        }
        Dialog {
            id: renameDialog
            parent: Overlay.overlay
            anchors.centerIn: parent
            width: Math.min(440, parent.width - 2 * Theme.foundation.space.xl)
            modal: true
            title: qsTr("Zmień nazwę")
            standardButtons: Dialog.Save | Dialog.Cancel
            TextField {
                id: nameField
                width: parent.width
                focus: true
                text: qsTr("Zdjęcia z wakacji")
                onAccepted: renameDialog.accept()
            }
            onAccepted: dialogResult.text = qsTr("Wynik: nowa nazwa „%1”").arg(nameField.text)
            onRejected: dialogResult.text = qsTr("Wynik: anulowano")
        }
        Dialog {
            id: modelessDialog
            parent: Overlay.overlay
            x: parent.width - width - Theme.foundation.space.xl
            y: Theme.foundation.space.xl
            width: 320
            modal: false
            title: qsTr("Okno niemodalne")
            standardButtons: Dialog.Close
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: qsTr("Nie przyciemnia treści i nie blokuje reszty okna.")
            }
        }
    }
}

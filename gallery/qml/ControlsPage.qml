// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// E. Controls: the eight P0 controls of Tuxon.UI.Style, each in its states.
// The state → token maps are in docs/design-language/components/CONTROLS-P0.md.
GalleryPage {
    id: page

    description: qsTr("Kontrolki P0 stylu Tuxon.UI.Style. Najedź wskaźnikiem, kliknij, przytrzymaj i przejdź klawiszem Tab, aby zobaczyć stany hover, pressed i focus. Mapy stan → token: CONTROLS-P0.md.")

    GallerySection {
        title: "Label"
        Label { text: qsTr("Etykieta (body, text.primary)") }
        Label { text: qsTr("Etykieta nieaktywna (text.disabled)"); enabled: false }
        Label { text: qsTr("Tekst z <a href=\"https://tuxon.example\">odnośnikiem</a> (accent.text)"); textFormat: Text.StyledText }
        Label { text: qsTr("Etykieta z fontem roli heading"); font: Typography.heading.font }
    }

    GallerySection {
        title: "Button"
        description: qsTr("Warianty: standardowy, akcentowy (highlighted), destrukcyjny (rola DestructiveRole), płaski (flat) i przełączany (checkable).")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Button { text: qsTr("Standardowy") }
            Button { text: qsTr("Akcentowy"); highlighted: true }
            Button { text: qsTr("Usuń"); DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole; icon.name: "edit-delete-symbolic" }
            Button { text: qsTr("Płaski"); flat: true }
            Button { text: qsTr("Przełączany"); checkable: true }
            Button { text: qsTr("Z ikoną"); icon.name: "document-save-symbolic" }
        }
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Button { text: qsTr("Nieaktywny"); enabled: false }
            Button { text: qsTr("Akcentowy nieaktywny"); highlighted: true; enabled: false }
            Button { text: qsTr("Destrukcyjny nieaktywny"); DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole; enabled: false }
            Button { text: qsTr("Włączony nieaktywny"); checkable: true; checked: true; enabled: false }
            Button { text: qsTr("Wciśnięty (down)"); down: true }
        }
        StateNote { text: qsTr("Enter i Spacja aktywują przycisk z fokusem. Stan pressed pokazuje też przycisk z ustawionym down.") }
    }

    GallerySection {
        title: "ToolButton"
        description: qsTr("Przycisk paska narzędzi. Przycisk z samą ikoną pokazuje nazwę w dymku i ma ją jako nazwę dostępności.")
        RowLayout {
            spacing: Theme.foundation.space.xs
            ToolButton { icon.name: "edit-find-symbolic"; text: qsTr("Szukaj"); display: AbstractButton.IconOnly }
            ToolButton { icon.name: "edit-copy-symbolic"; text: qsTr("Kopiuj"); display: AbstractButton.IconOnly }
            ToolButton { icon.name: "edit-paste-symbolic"; text: qsTr("Wklej"); display: AbstractButton.IconOnly }
            ToolButton { icon.name: "format-text-bold-symbolic"; text: qsTr("Pogrubienie"); display: AbstractButton.IconOnly; checkable: true; checked: true }
            ToolButton { icon.name: "edit-delete-symbolic"; text: qsTr("Usuń"); display: AbstractButton.IconOnly; enabled: false }
            ToolButton { icon.name: "view-refresh-symbolic"; text: qsTr("Odśwież") }
            ToolButton { text: qsTr("Tylko tekst") }
        }
    }

    GallerySection {
        title: "TextField"
        description: qsTr("Pole na powierzchni inset z granicą border.control; hover pogrubia granicę. Fokus edycji: obramowanie border.focus; fokus z klawiatury dodaje pierścień.")
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.foundation.space.lg
            rowSpacing: Theme.foundation.space.md
            Label { text: qsTr("Puste z podpowiedzią") }
            TextField { Layout.fillWidth: true; placeholderText: qsTr("Wpisz nazwę pliku…") }
            Label { text: qsTr("Wypełnione") }
            TextField { Layout.fillWidth: true; text: qsTr("Raport kwartalny — wrzesień.odt") }
            Label { text: qsTr("Tylko do odczytu") }
            TextField { Layout.fillWidth: true; text: qsTr("/home/użytkownik/Dokumenty"); readOnly: true }
            Label { text: qsTr("Nieaktywne") }
            TextField { Layout.fillWidth: true; text: qsTr("Niedostępne"); enabled: false }
            Label { text: qsTr("Liczba 1–100 (walidator)") }
            TextField { Layout.fillWidth: true; text: "250"; validator: IntValidator { bottom: 1; top: 100 } }
            Label { text: qsTr("Hasło") }
            TextField { Layout.fillWidth: true; text: "tajne-hasło"; echoMode: TextInput.Password }
        }
        StateNote { text: qsTr("Wartość odrzucona przez walidator ma obramowanie status.error; komunikat tekstem dostarcza aplikacja. Zaznacz tekst, aby zobaczyć state.selection.*.") }
    }

    GallerySection {
        title: "ScrollBar, ScrollView"
        description: qsTr("Pasek jest widoczny, gdy treść się nie mieści, także przy przewijaniu klawiaturą. Uchwyt pogrubia się po wskazaniu.")
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.lg
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.foundation.size.large * 4
                radius: Theme.foundation.radius.item
                color: Theme.colors.surface.inset
                ScrollView {
                    id: textScroll
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.sm
                    contentWidth: availableWidth
                    Label {
                        // The bar lies over the content: the text leaves room for it.
                        width: textScroll.availableWidth - textScroll.ScrollBar.vertical.width
                        wrapMode: Text.Wrap
                        text: Array(12).fill(qsTr("Długi tekst w obszarze przewijanym. Przewiń kółkiem myszy, przeciągnij uchwyt albo kliknij tor paska.")).join(" ")
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.foundation.size.large * 4
                radius: Theme.foundation.radius.item
                color: Theme.colors.surface.inset
                ListView {
                    id: keyList
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.xs
                    clip: true
                    focus: true
                    keyNavigationEnabled: true
                    model: 40
                    delegate: ItemDelegate {
                        required property int index
                        width: keyList.width
                        text: qsTr("Wiersz %1 — strzałki przewijają listę").arg(index + 1)
                        highlighted: ListView.isCurrentItem
                        onClicked: keyList.currentIndex = index
                    }
                    ScrollBar.vertical: ScrollBar {}
                    Accessible.name: qsTr("Lista przewijana klawiaturą")
                }
            }
        }
    }

    GallerySection {
        title: "ItemDelegate"
        description: qsTr("Wiersz listy. Element bieżący (highlighted) lub zaznaczony (checked) ma tło state.selected i pasek akcentu, nie tylko tło (R-08).")
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: delegates.implicitHeight + 2 * Theme.foundation.space.xs
            radius: Theme.foundation.radius.card
            color: Theme.colors.surface.base
            border.width: Theme.foundation.border.width
            border.color: Theme.colors.border.subtle
            ColumnLayout {
                id: delegates
                x: 0
                y: Theme.foundation.space.xs
                width: parent.width
                spacing: 0
                ItemDelegate { Layout.fillWidth: true; text: qsTr("Pobrane"); icon.name: "folder-download-symbolic" }
                ItemDelegate { Layout.fillWidth: true; text: qsTr("Dokumenty (bieżący)"); icon.name: "folder-documents-symbolic"; highlighted: true }
                ItemDelegate { Layout.fillWidth: true; text: qsTr("Obrazy (przełączany)"); icon.name: "folder-pictures-symbolic"; checkable: true }
                ItemDelegate { Layout.fillWidth: true; text: qsTr("Muzyka (nieaktywny)"); icon.name: "folder-music-symbolic"; enabled: false }
                ItemDelegate { Layout.fillWidth: true; text: qsTr("Wideo (nieaktywny, zaznaczony)"); icon.name: "folder-videos-symbolic"; enabled: false; highlighted: true }
            }
        }
    }

    GallerySection {
        title: "ToolTip"
        description: qsTr("Dymek na surface.overlay, rola caption. Pojawia się po opóźnieniu; tekst jest nazwą dostępności.")
        RowLayout {
            spacing: Theme.foundation.space.md
            Button {
                text: qsTr("Najedź, aby zobaczyć dymek")
                ToolTip.visible: hovered
                ToolTip.delay: Application.styleHints.mousePressAndHoldInterval
                ToolTip.text: qsTr("Dymek z opisem działania przycisku")
            }
            Button {
                id: pinned
                text: qsTr("Pokaż dymek na stałe")
                checkable: true
                ToolTip.visible: pinned.checked
                ToolTip.text: qsTr("Długi dymek: zawija się, gdy tekst nie mieści się w szerokości okna, i zachowuje polskie znaki — żółć, gęś, jaźń.")
            }
        }
    }

    GallerySection {
        title: "Popup"
        description: qsTr("Baza menu, okien dialogowych i list rozwijanych: surface.overlay, obramowanie, promień radius.card. Escape zamyka popup.")
        RowLayout {
            spacing: Theme.foundation.space.md
            Button { text: qsTr("Otwórz popup"); onClicked: plainPopup.open() }
            Button { text: qsTr("Otwórz popup modalny"); onClicked: modalPopup.open() }
        }
        StateNote { text: qsTr("Popup modalny blokuje treść, ale jej nie przyciemnia: krycie surface.backdrop nie jest jeszcze zdefiniowane (TBD-C04).") }

        Popup {
            id: plainPopup
            focus: true
            x: Theme.foundation.space.xl
            y: Theme.foundation.space.xl
            ColumnLayout {
                spacing: Theme.foundation.space.sm
                Label { text: qsTr("Zwykły popup"); font: Typography.heading.font }
                Label { text: qsTr("Kliknij poza nim albo naciśnij Escape.") }
                Button { text: qsTr("Zamknij"); onClicked: plainPopup.close() }
            }
        }
        Popup {
            id: modalPopup
            modal: true
            focus: true
            anchors.centerIn: Overlay.overlay
            ColumnLayout {
                spacing: Theme.foundation.space.sm
                Label { text: qsTr("Popup modalny"); font: Typography.heading.font }
                Label { text: qsTr("Treść pod spodem jest zablokowana do zamknięcia.") }
                TextField { placeholderText: qsTr("Pole w popupie"); Layout.fillWidth: true }
                RowLayout {
                    spacing: Theme.foundation.space.sm
                    Button { text: qsTr("Zatwierdź"); highlighted: true; onClicked: modalPopup.close() }
                    Button { text: qsTr("Anuluj"); onClicked: modalPopup.close() }
                }
            }
        }
    }
}

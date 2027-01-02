// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Components

// Messages and states (P1-C): ProgressBar, BusyIndicator, InfoBanner,
// EmptyState, ErrorState, LoadingState and StatusIndicator. The state → token
// maps are in docs/design-language/components/COMPONENTS-P1.md.
GalleryPage {
    id: page

    description: qsTr("Postęp, komunikaty i stany treści P1. Typ komunikatu pokazują kształt symbolu i tekst, nie tylko kolor. Przy ograniczonym ruchu wskaźniki są statyczne. Mapy stan → token: COMPONENTS-P1.md.")

    GallerySection {
        title: "ProgressBar"
        description: qsTr("Pasek określony pokazuje wartość; nieokreślony — przesuwany odcinek, a przy ograniczonym ruchu statyczny wzór przerywany na całym torze.")
        Slider {
            id: progressValue
            Layout.preferredWidth: 300
            from: 0
            to: 100
            value: 40
            Accessible.name: qsTr("Wartość postępu")
        }
        GridLayout {
            columns: 2
            columnSpacing: Theme.foundation.space.lg
            rowSpacing: Theme.foundation.space.md
            Label { text: qsTr("Określony") }
            ProgressBar { Layout.preferredWidth: 300; from: 0; to: 100; value: progressValue.value; Accessible.name: qsTr("Pobieranie") }
            Label { text: qsTr("Nieokreślony") }
            ProgressBar { Layout.preferredWidth: 300; indeterminate: true; Accessible.name: qsTr("Przygotowywanie") }
            Label { text: qsTr("Nieaktywny") }
            ProgressBar { Layout.preferredWidth: 300; from: 0; to: 100; value: 60; enabled: false; Accessible.name: qsTr("Synchronizacja") }
        }
    }

    GallerySection {
        title: "BusyIndicator"
        description: qsTr("Osiem kropek obraca się skokowo; przy ograniczonym ruchu kropki stoją. Wyłączony wskaźnik znika i nie działa w tle.")
        RowLayout {
            spacing: Theme.foundation.space.xl
            BusyIndicator { running: busySwitch.checked; Accessible.name: qsTr("Trwa praca") }
            Switch { id: busySwitch; text: qsTr("Działa"); checked: true }
        }
    }

    GallerySection {
        title: "InfoBanner"
        description: qsTr("Cztery typy komunikatu. Ostrzeżenie i błąd mają rolę dostępności AlertMessage. Długie teksty zawijają się.")
        InfoBanner {
            Layout.fillWidth: true
            type: InfoBanner.Info
            title: qsTr("Nowa wersja")
            text: qsTr("Dostępna jest aktualizacja systemu.")
            actionText: qsTr("Pokaż")
        }
        InfoBanner {
            Layout.fillWidth: true
            type: InfoBanner.Success
            title: qsTr("Zapisano")
            text: qsTr("Zmiany zostały zapisane.")
            closable: true
            closeButtonText: qsTr("Zamknij")
            onClosed: visible = false
        }
        InfoBanner {
            Layout.fillWidth: true
            type: InfoBanner.Warning
            title: qsTr("Mało miejsca na dysku")
            text: qsTr("Zostało mniej niż 2 GB. Usuń niepotrzebne pliki albo przenieś je na inny dysk, aby uniknąć przerwania kopii zapasowej zaplanowanej na dzisiejszą noc.")
            actionText: qsTr("Zwolnij miejsce")
        }
        InfoBanner {
            Layout.fillWidth: true
            type: InfoBanner.Error
            title: qsTr("Nie udało się połączyć")
            text: qsTr("Serwer nie odpowiada.")
            actionText: qsTr("Ponów")
            closable: true
            closeButtonText: qsTr("Zamknij")
            onClosed: visible = false
        }
    }

    GallerySection {
        title: qsTr("EmptyState, ErrorState, LoadingState")
        description: qsTr("Stany obszaru treści: pusty, błąd i ładowanie. Tekst jest nośnikiem informacji także przy ograniczonym ruchu.")
        GridLayout {
            Layout.fillWidth: true
            columns: width > 900 ? 3 : 1
            columnSpacing: Theme.foundation.space.md
            rowSpacing: Theme.foundation.space.md
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 260
                color: Theme.colors.background.primary
                radius: Theme.foundation.radius.card
                EmptyState {
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.lg
                    iconName: "folder-symbolic"
                    title: qsTr("Brak plików")
                    description: qsTr("Przeciągnij pliki tutaj albo utwórz nowy.")
                    actionText: qsTr("Nowy plik")
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 260
                color: Theme.colors.background.primary
                radius: Theme.foundation.radius.card
                ErrorState {
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.lg
                    title: qsTr("Nie udało się wczytać")
                    description: qsTr("Sprawdź połączenie z siecią i spróbuj ponownie.")
                    actionText: qsTr("Spróbuj ponownie")
                }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 260
                color: Theme.colors.background.primary
                radius: Theme.foundation.radius.card
                LoadingState {
                    anchors.fill: parent
                    anchors.margins: Theme.foundation.space.lg
                    text: qsTr("Wczytywanie wiadomości…")
                }
            }
        }
    }

    GallerySection {
        title: "StatusIndicator"
        description: qsTr("Stan obiektu: kształt symbolu (koło ze znacznikiem, romb z wykrzyknikiem, koło z krzyżykiem, koło z „i”, pusty pierścień) i tekst.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.xl
            StatusIndicator { type: StatusIndicator.Success; text: qsTr("Działa") }
            StatusIndicator { type: StatusIndicator.Warning; text: qsTr("Wymaga uwagi") }
            StatusIndicator { type: StatusIndicator.Error; text: qsTr("Zatrzymana") }
            StatusIndicator { type: StatusIndicator.Info; text: qsTr("Aktualizowanie") }
            StatusIndicator { type: StatusIndicator.Neutral; text: qsTr("Nieznany") }
        }
    }
}

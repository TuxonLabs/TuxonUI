// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import TuxonUIGallery

// A. Overview: the library, the active theme and a small example layout.
GalleryPage {
    id: page

    required property GalleryTools tools

    description: qsTr("TuxonUI to natywna biblioteka Qt 6/QML języka wizualnego Tuxon (TDL). Gallery pokazuje fundamenty, kontrolki stylu Tuxon.UI.Style, komponenty Tuxon.UI.Components i ich stany oraz przykładową aplikację. Wszystkie kolory i wymiary pochodzą z tokenów biblioteki.")

    GallerySection {
        title: qsTr("Biblioteka")

        GridLayout {
            id: info
            readonly property var entries: [
                [qsTr("Wersja biblioteki"), Theme.libraryVersion],
                [qsTr("Tokeny kolorów (Color System)"), Theme.tokensVersion],
                [qsTr("Foundation Tokens"), Theme.foundationTokensVersion],
                [qsTr("Font interfejsu"), Typography.family + " (" + Typography.familyStatus + ")"],
                [qsTr("Styl Qt Quick Controls"), "Tuxon.UI.Style"],
                [qsTr("Komponenty"), "Tuxon.UI.Components"],
                [qsTr("Gallery"), page.tools.version],
                [qsTr("Platforma Qt"), page.tools.platform]
            ]
            flow: GridLayout.TopToBottom
            rows: info.entries.length
            columnSpacing: Theme.foundation.space.xl
            rowSpacing: Theme.foundation.space.xs
            Repeater {
                model: info.entries
                delegate: Label {
                    required property var modelData
                    text: modelData[0]
                    color: Theme.colors.text.secondary
                }
            }
            Repeater {
                model: info.entries
                delegate: Label {
                    required property var modelData
                    text: modelData[1]
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Aktywny motyw")
        description: qsTr("Motyw rozstrzyga biblioteka: jawny wybór aplikacji, a w trybie systemowym portal XDG lub Qt, z jasnym motywem jako wartością zapasową. Zmień motyw przyciskami w nagłówku.")
        Label {
            text: qsTr("Tryb: %1 · wynik: %2 · źródło: %3 · stan środowiska: %4")
                  .arg(Theme.mode === Theme.Mode.System ? qsTr("systemowy") : Theme.mode === Theme.Mode.Light ? qsTr("jasny") : qsTr("ciemny"))
                  .arg(Theme.resolvedScheme === Theme.Scheme.Dark ? qsTr("ciemny") : qsTr("jasny"))
                  .arg(Theme.source)
                  .arg(Theme.environmentStatus)
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }
    }

    GallerySection {
        title: qsTr("Przykładowy układ")
        description: qsTr("Formularz zbudowany wyłącznie z kontrolek P0.")

        Label { text: qsTr("Nazwa urządzenia") }
        TextField {
            Layout.fillWidth: true
            Layout.maximumWidth: Theme.foundation.size.large * 10
            placeholderText: qsTr("np. laptop-łukasza")
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Nazwa jest widoczna dla innych urządzeń w sieci lokalnej.")
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
        }
        RowLayout {
            spacing: Theme.foundation.space.sm
            Button { text: qsTr("Zapisz"); highlighted: true }
            Button { text: qsTr("Anuluj") }
            Item { Layout.fillWidth: true }
            ToolButton {
                icon.name: "help-about-symbolic"
                text: qsTr("Informacje")
                display: AbstractButton.IconOnly
            }
        }
    }
}

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Tuxon.UI
import TuxonUIGallery

// G. Scaling & Accessibility: the real Qt scale (chosen at start-up), the
// text scale (changed while running), control growth, keyboard and focus.
GalleryPage {
    id: page

    required property GalleryTools tools

    description: qsTr("Skala ekranu Qt i skala tekstu to dwa różne mechanizmy. Skalę Qt ustawia się przy uruchomieniu (QT_SCALE_FACTOR); skalę tekstu można zmieniać w działającej aplikacji.")

    GallerySection {
        title: qsTr("Skala ekranu Qt (przy uruchomieniu)")
        Label {
            Layout.fillWidth: true
            text: qsTr("QT_SCALE_FACTOR: %1 · współczynnik pikseli ekranu: %2").arg(page.tools.qtScaleFactor).arg(Screen.devicePixelRatio)
            wrapMode: Text.Wrap
        }
        StateNote { text: qsTr("Aby sprawdzić 125%, 150% lub 200%, uruchom Gallery ponownie, np. QT_SCALE_FACTOR=1.5 tuxonui-gallery. Gallery nie zmienia ustawień systemu.") }
    }

    GallerySection {
        title: qsTr("Skala tekstu (w działającej aplikacji)")
        description: qsTr("Mnoży rozmiar i interlinię ról typograficznych. Kontrolki rosną z tekstem; wysokości z tokenów size.* są minimalne.")
        SettingRow {
            label: qsTr("Skala tekstu: %1%").arg(Math.round(Theme.textScale * 100))
            TextScaleButtons {}
        }
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Button { id: growButton; text: qsTr("Przycisk") }
            TextField { id: growField; placeholderText: qsTr("Pole tekstowe") }
            ToolButton { id: growTool; icon.name: "edit-find-symbolic"; text: qsTr("Szukaj") }
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Wysokość: przycisk %1 px, pole %2 px, przycisk narzędzi %3 px (minimum size.standard = %4 px)")
                  .arg(growButton.height).arg(growField.height).arg(growTool.height).arg(Theme.foundation.size.standard)
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
        }
    }

    GallerySection {
        title: qsTr("Dłuższe etykiety i polskie znaki")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Button { text: qsTr("Zastosuj zmiany i uruchom ponownie wszystkie usługi") }
            Button { text: qsTr("Źródło: Łódź, Gdańsk, Częstochowa"); highlighted: true }
            Button { text: qsTr("Usuń trwale wszystkie zaznaczone pliki"); DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole }
        }
        ItemDelegate {
            Layout.fillWidth: true
            text: qsTr("Bardzo długa nazwa elementu listy, która nie mieści się w dostępnej szerokości i jest skracana wielokropkiem — Żółć gęślą jaźń")
            icon.name: "text-x-generic-symbolic"
        }
        Label {
            Layout.fillWidth: true
            text: "ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż — Żółw, gżegżółka, źdźbło"
            font: Typography.title.font
            wrapMode: Text.Wrap
        }
    }

    GallerySection {
        title: qsTr("Klawiatura i fokus")
        description: qsTr("Tab i Shift+Tab przenoszą fokus w kolejności układu; pierścień fokusu pojawia się tylko przy obsłudze klawiaturą. Enter i Spacja aktywują przyciski, Escape zamyka popupy.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Button { text: qsTr("Pierwszy") }
            Button { text: qsTr("Główna akcja"); highlighted: true }
            TextField { placeholderText: qsTr("Pole") }
            ToolButton { icon.name: "edit-undo-symbolic"; text: qsTr("Cofnij"); display: AbstractButton.IconOnly }
            Button { text: qsTr("Ostatni"); flat: true }
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Element z fokusem: %1").arg(page.Window.activeFocusItem && page.Window.activeFocusItem.Accessible.name
                                                     ? page.Window.activeFocusItem.Accessible.name : qsTr("brak"))
            font: Typography.caption.font
            color: Theme.colors.text.secondary
        }
    }
}

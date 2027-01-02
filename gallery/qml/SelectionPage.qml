// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Components

// Choice and data (P1-A): CheckBox, Switch, Slider, ComboBox and a list used
// as a table with ListHeader. The state → token maps are in
// docs/design-language/components/COMPONENTS-P1.md.
GalleryPage {
    id: page

    description: qsTr("Kontrolki wyboru i danych P1. Najedź wskaźnikiem, kliknij i przejdź klawiszem Tab, aby zobaczyć stany. Granice kontrolek mają kolor border.control (co najmniej 3:1). Mapy stan → token: COMPONENTS-P1.md.")

    GallerySection {
        title: "CheckBox"
        description: qsTr("Stan zaznaczenia pokazuje znacznik lub kreska, nie tylko kolor. Spacja przełącza pole z fokusem.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.lg
            CheckBox { text: qsTr("Niezaznaczone") }
            CheckBox { text: qsTr("Zaznaczone"); checked: true }
            CheckBox { text: qsTr("Trójstanowe"); tristate: true; checkState: Qt.PartiallyChecked }
            CheckBox { text: qsTr("Nieaktywne"); enabled: false }
            CheckBox { text: qsTr("Zaznaczone nieaktywne"); checked: true; enabled: false }
        }
        // A parent box that shows "partially checked" for its group.
        ColumnLayout {
            spacing: 0
            CheckBox {
                id: all
                text: qsTr("Wszystkie powiadomienia")
                tristate: true
                checkState: mail.checked && updates.checked ? Qt.Checked
                          : mail.checked || updates.checked ? Qt.PartiallyChecked : Qt.Unchecked
                nextCheckState: () => {
                    const on = all.checkState !== Qt.Checked
                    mail.checked = on
                    updates.checked = on
                    return on ? Qt.Checked : Qt.Unchecked
                }
            }
            CheckBox { id: mail; Layout.leftMargin: Theme.foundation.space.xl; text: qsTr("Poczta"); checked: true }
            CheckBox { id: updates; Layout.leftMargin: Theme.foundation.space.xl; text: qsTr("Aktualizacje systemu") }
        }
        CheckBox {
            Layout.fillWidth: true
            text: qsTr("Długa etykieta pola wyboru zawija się w kolejnych wierszach zamiast być obcinana, także przy powiększonym tekście i w tłumaczeniach dłuższych niż oryginał.")
        }
    }

    GallerySection {
        title: "Switch"
        description: qsTr("Przełącznik działa od razu. Stan pokazuje położenie uchwytu: na początku — wyłączony, na końcu — włączony.")
        SettingRow {
            label: qsTr("Wi-Fi")
            description: qsTr("Łączenie z zapamiętanymi sieciami")
            Switch { checked: true; Accessible.name: qsTr("Wi-Fi") }
        }
        SettingRow {
            label: qsTr("Tryb samolotowy")
            Switch { Accessible.name: qsTr("Tryb samolotowy") }
        }
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.lg
            Switch { text: qsTr("Z etykietą") }
            Switch { text: qsTr("Nieaktywny"); enabled: false }
            Switch { text: qsTr("Włączony nieaktywny"); checked: true; enabled: false }
        }
    }

    GallerySection {
        title: "Slider"
        description: qsTr("Strzałki zmieniają wartość o krok, PageUp i PageDown o 10 kroków, Home i End ustawiają minimum i maksimum. Wartość jest dostępna dla czytnika ekranu.")
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Label { text: qsTr("Głośność") }
            Slider {
                id: volume
                Layout.fillWidth: true
                from: 0
                to: 100
                stepSize: 1
                value: 40
                Accessible.name: qsTr("Głośność")
            }
            Label {
                Layout.preferredWidth: Theme.foundation.size.large
                text: Math.round(volume.value) + "%"
                horizontalAlignment: Text.AlignRight
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Label { text: qsTr("Nieaktywny") }
            Slider { Layout.fillWidth: true; value: 0.6; enabled: false }
        }
        RowLayout {
            spacing: Theme.foundation.space.xl
            Slider { orientation: Qt.Vertical; value: 0.3; Layout.preferredHeight: Theme.foundation.size.large * 3 }
            Slider { orientation: Qt.Vertical; value: 0.8; Layout.preferredHeight: Theme.foundation.size.large * 3 }
            StateNote { Layout.fillWidth: true; text: qsTr("Suwak pionowy: maksimum na górze. W układzie od prawej do lewej minimum suwaka poziomego jest po prawej.") }
        }
    }

    GallerySection {
        title: "ComboBox"
        description: qsTr("Zamknięta lista wygląda jak przycisk standardowy ze strzałką. Spacja, Enter albo Alt+↓ otwierają listę, Escape zamyka ją bez zmiany. Lista nie przyciemnia strony.")
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Theme.foundation.space.lg
            rowSpacing: Theme.foundation.space.md
            Label { text: qsTr("Wybór") }
            ComboBox {
                Layout.fillWidth: true
                model: [qsTr("Automatycznie"), qsTr("Jasny"), qsTr("Ciemny")]
                Accessible.name: qsTr("Motyw")
            }
            Label { text: qsTr("Długa lista") }
            ComboBox {
                Layout.fillWidth: true
                model: [qsTr("Polski"), qsTr("Angielski"), qsTr("Niemiecki"), qsTr("Francuski"), qsTr("Hiszpański"),
                        qsTr("Włoski"), qsTr("Czeski"), qsTr("Słowacki"), qsTr("Ukraiński"), qsTr("Litewski"),
                        qsTr("Szwedzki"), qsTr("Norweski"), qsTr("Duński"), qsTr("Fiński"), qsTr("Węgierski")]
                Accessible.name: qsTr("Język")
            }
            Label { text: qsTr("Edytowalna") }
            ComboBox {
                Layout.fillWidth: true
                editable: true
                model: ["100%", "125%", "150%", "200%"]
                Accessible.name: qsTr("Powiększenie")
            }
            Label { text: qsTr("Nieaktywna") }
            ComboBox { Layout.fillWidth: true; model: [qsTr("Niedostępna")]; enabled: false }
        }
    }

    GallerySection {
        id: tableSection
        title: qsTr("Lista jako tabela (ItemDelegate i ListHeader)")
        description: qsTr("Nagłówek pokazuje i zgłasza kolejność sortowania; dane sortuje aplikacja. Wiersz bieżący ma tło state.selected i pasek zaznaczenia. Strzałki przesuwają zaznaczenie, a czytnik ekranu ogłasza kolejność sortowania.")

        ListModel {
            id: processes
            ListElement { name: "tuxon-shell"; memory: 182; cpu: 3.1 }
            ListElement { name: "tuxonui-gallery"; memory: 96; cpu: 1.4 }
            ListElement { name: "portal"; memory: 24; cpu: 0.2 }
            ListElement { name: "audio"; memory: 41; cpu: 0.8 }
            ListElement { name: "menedżer plików"; memory: 133; cpu: 0.0 }
            ListElement { name: "edytor tekstu"; memory: 77; cpu: 0.5 }
        }
        function sortBy(column: int, order: int) {
            const key = ["name", "memory", "cpu"][column]
            const rows = []
            for (let i = 0; i < processes.count; ++i)
                rows.push({ name: processes.get(i).name, memory: processes.get(i).memory, cpu: processes.get(i).cpu })
            rows.sort((a, b) => (a[key] < b[key] ? -1 : a[key] > b[key] ? 1 : 0) * (order === Qt.AscendingOrder ? 1 : -1))
            processes.clear()
            for (const r of rows)
                processes.append(r)
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            ListHeader {
                id: tableHeader
                Layout.fillWidth: true
                ascendingText: qsTr("sortowanie rosnąco")
                descendingText: qsTr("sortowanie malejąco")
                ListHeaderColumn { title: qsTr("Nazwa"); sortable: true }
                ListHeaderColumn { title: qsTr("Pamięć (MB)"); preferredWidth: Theme.foundation.size.standard * 4; sortable: true }
                ListHeaderColumn { title: qsTr("Procesor (%)"); preferredWidth: Theme.foundation.size.standard * 4; sortable: true }
                onSortRequested: (column, order) => tableSection.sortBy(column, order)
            }
            ListView {
                id: table
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.foundation.size.standard * 5
                clip: true
                model: processes
                keyNavigationEnabled: true
                activeFocusOnTab: true
                currentIndex: 0
                ScrollBar.vertical: ScrollBar {}
                Accessible.role: Accessible.Table
                Accessible.name: qsTr("Procesy")
                delegate: ItemDelegate {
                    id: row
                    required property int index
                    required property string name
                    required property real memory
                    required property real cpu
                    width: ListView.view.width
                    highlighted: ListView.isCurrentItem
                    text: row.name
                    onClicked: table.currentIndex = row.index
                    contentItem: Item {
                        implicitHeight: Typography.body.lineHeight
                        Repeater {
                            model: [row.name, Math.round(row.memory).toString(), row.cpu.toFixed(1)]
                            delegate: Label {
                                required property string modelData
                                required property int index
                                // The cell of column "index" below the header cell.
                                x: tableHeader.columnX(index) - row.leftPadding + Theme.foundation.space.md
                                width: tableHeader.columnWidth(index) - 2 * Theme.foundation.space.md
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }
    }
}

// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI

// C. Typography: the five roles, Polish characters, multi-line text and the
// family actually used.
GalleryPage {
    id: page

    readonly property string pangram: qsTr("Zażółć gęślą jaźń — ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż")

    description: qsTr("Typography System 1.0: pięć ról, rozmiary, wagi i interlinie z tokenów. Skala tekstu mnoży rozmiar i interlinię.")

    GallerySection {
        title: qsTr("Rodzina fontu")
        Label {
            Layout.fillWidth: true
            text: qsTr("Żądana: %1 · używana: %2 · stan: %3").arg(Typography.requestedFamily).arg(Typography.family).arg(Typography.familyStatus)
            wrapMode: Text.Wrap
        }
        Label {
            Layout.fillWidth: true
            text: Typography.diagnostics
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
        }
    }

    GallerySection {
        title: qsTr("Role typograficzne")
        description: qsTr("Rozmiar / interlinia / waga w pikselach logicznych przy bieżącej skali tekstu.")
        SettingRow {
            label: qsTr("Skala tekstu")
            description: qsTr("Zmiana w działającej aplikacji; nie zmienia skali ekranu Qt.")
            TextScaleButtons {}
        }
        Repeater {
            model: [
                { name: "title", role: Typography.title, use: qsTr("tytuł strony") },
                { name: "heading", role: Typography.heading, use: qsTr("nagłówek sekcji") },
                { name: "bodyLarge", role: Typography.bodyLarge, use: qsTr("tekst wyróżniony") },
                { name: "body", role: Typography.body, use: qsTr("tekst podstawowy, etykiety kontrolek") },
                { name: "caption", role: Typography.caption, use: qsTr("tekst pomocniczy, podpisy") }
            ]
            delegate: ColumnLayout {
                id: sample
                required property var modelData
                Layout.fillWidth: true
                spacing: 0
                Label {
                    text: sample.modelData.name + " · " + sample.modelData.role.pixelSize + " / "
                          + sample.modelData.role.lineHeight + " / " + sample.modelData.role.weight
                          + " · " + sample.modelData.use
                    font: Typography.caption.font
                    color: Theme.colors.text.secondary
                }
                Label {
                    Layout.fillWidth: true
                    text: page.pangram
                    font: sample.modelData.role.font
                    elide: Text.ElideRight
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Tekst wielowierszowy")
        description: qsTr("Interlinia roli body; polskie znaki górne i dolne nie mogą być przycinane.")
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: qsTr("Pchnąć w tę łódź jeża lub ośm skrzyń fig. Źdźbło trawy, gżegżółka i chrząszcz brzmią w trzcinie. Każdy wiersz ma tę samą wysokość, wyznaczoną przez token interlinii, a nie przez metryki fontu. Dzięki temu układ jest przewidywalny w Selawiku, w Noto Sans i w foncie systemowym.")
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            text: qsTr("Tekst pomocniczy (caption): Żółw ćwiczy łyżwiarstwo na śliskiej tafli, a jeż ogląda zmagania z brzegu.")
        }
    }

    GallerySection {
        title: qsTr("Wagi")
        RowLayout {
            spacing: Theme.foundation.space.xl
            Label { text: qsTr("Regular 400 — Żółć"); font.family: Typography.family; font.pixelSize: Typography.bodyLarge.pixelSize; font.weight: Theme.foundation.typeWeight.body }
            Label { text: qsTr("Semibold 600 — Żółć"); font.family: Typography.family; font.pixelSize: Typography.bodyLarge.pixelSize; font.weight: Theme.foundation.typeWeight.heading }
        }
    }
}

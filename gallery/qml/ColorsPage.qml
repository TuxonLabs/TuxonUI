// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import TuxonUIGallery

// B. Colours: every semantic colour token of the active theme, by group.
// Paths and values are read from Theme.colors; the Gallery keeps no list.
GalleryPage {
    id: page

    required property GalleryTools tools
    readonly property var paths: page.tools.leaves(Theme.colors)

    description: qsTr("Tokeny semantyczne Color System %1 w aktywnym motywie. Wartości zmieniają się z motywem; nazwy pozostają te same.").arg(Theme.tokensVersion)

    Repeater {
        model: [
            { group: "background", title: qsTr("Tła"), text: qsTr("Najniższy poziom: tło okna i kanwa robocza.") },
            { group: "surface", title: qsTr("Powierzchnie"), text: qsTr("Base, raised, inset, overlay i backdrop (Visual Surfaces).") },
            { group: "text", title: qsTr("Teksty"), text: qsTr("Role tekstu: podstawowy, drugorzędny, trzeciorzędny, nieaktywny i odwrócony.") },
            { group: "accent", title: qsTr("Akcent"), text: qsTr("Tuxon Blue: elementy aktywne, wybrane i główne akcje.") },
            { group: "status", title: qsTr("Statusy"), text: qsTr("Sukces, ostrzeżenie, błąd i informacja; wartość dla tekstu i ikony, powierzchnia dla tła komunikatu.") },
            { group: "state", title: qsTr("Stany"), text: qsTr("Hover, pressed, selected, focus, wskaźnik na powierzchniach stanów, disabled i zaznaczenie tekstu.") },
            { group: "border", title: qsTr("Obramowania"), text: qsTr("Od dekoracyjnego subtle do focus; control to granica kontrolek rozpoznawanych tylko po obramowaniu (co najmniej 3:1).") },
            { group: "glass", title: qsTr("Glass (materiał Tinted)"), text: qsTr("Kolory z kanałem alfa; materiał Tinted pokazuje strona Wygląd i efekty.") }
        ]
        delegate: GallerySection {
            id: group
            required property var modelData
            title: modelData.title
            description: modelData.text

            Flow {
                Layout.fillWidth: true
                spacing: Theme.foundation.space.md
                Repeater {
                    model: page.paths.filter(p => p.startsWith(group.modelData.group + "."))
                    delegate: RowLayout {
                        id: swatch
                        required property string modelData
                        readonly property color value: page.tools.value(Theme.colors, swatch.modelData)
                        width: Theme.foundation.size.large * 6
                        spacing: Theme.foundation.space.sm

                        Rectangle {
                            Layout.preferredWidth: Theme.foundation.size.large
                            Layout.preferredHeight: Theme.foundation.size.large
                            radius: Theme.foundation.radius.item
                            color: swatch.value
                            border.width: Theme.foundation.border.width
                            border.color: Theme.colors.border.default
                            Accessible.ignored: true
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Label {
                                Layout.fillWidth: true
                                text: swatch.modelData.replace(".value", "")
                                elide: Text.ElideRight
                            }
                            Label {
                                text: swatch.value.toString().toUpperCase()
                                font: Typography.caption.font
                                color: Theme.colors.text.secondary
                            }
                        }
                    }
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Tekst na powierzchniach")
        description: qsTr("Role tekstu na powierzchniach, na których są używane.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.md
            Repeater {
                model: ["background.primary", "surface.base", "surface.raised", "surface.inset", "surface.overlay"]
                delegate: Rectangle {
                    id: tile
                    required property string modelData
                    width: Theme.foundation.size.large * 5
                    height: textColumn.implicitHeight + 2 * Theme.foundation.space.md
                    radius: Theme.foundation.radius.card
                    color: page.tools.value(Theme.colors, tile.modelData)
                    border.width: Theme.foundation.border.width
                    border.color: Theme.colors.border.subtle
                    ColumnLayout {
                        id: textColumn
                        x: Theme.foundation.space.md
                        y: Theme.foundation.space.md
                        width: tile.width - 2 * Theme.foundation.space.md
                        spacing: Theme.foundation.space.xs
                        Label { text: tile.modelData; font: Typography.caption.font; color: Theme.colors.text.secondary }
                        Label { text: "text.primary"; color: Theme.colors.text.primary }
                        Label { text: "text.secondary"; color: Theme.colors.text.secondary }
                        Label { text: "text.tertiary"; color: Theme.colors.text.tertiary }
                        Label { text: "accent.text"; color: Theme.colors.accent.text }
                    }
                }
            }
        }
    }
}

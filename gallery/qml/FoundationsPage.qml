// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import TuxonUIGallery

// D. Foundations: Surface, FocusIndicator, Separator, Icon and the
// Foundation Tokens (spacing, radii, sizes).
GalleryPage {
    id: page

    required property GalleryTools tools

    description: qsTr("Elementy modułu Tuxon.UI, na których zbudowany jest styl kontrolek, oraz Foundation Tokens %1.").arg(Theme.foundationTokensVersion)

    GallerySection {
        title: "Surface"
        description: qsTr("Powierzchnia Opaque (surface.base, promień radius.surface) jest zawsze dostępna. Tinted pokazuje strona Wygląd i efekty.")
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: surfaceRow.implicitHeight + 2 * Theme.foundation.space.lg
            radius: Theme.foundation.radius.card
            color: Theme.colors.background.primary
            RowLayout {
                id: surfaceRow
                x: Theme.foundation.space.lg
                y: Theme.foundation.space.lg
                width: parent.width - 2 * Theme.foundation.space.lg
                spacing: Theme.foundation.space.lg
                Repeater {
                    model: [qsTr("Surface (Opaque)"), qsTr("Druga powierzchnia")]
                    delegate: Surface {
                        required property string modelData
                        Layout.fillWidth: true
                        implicitHeight: Theme.foundation.size.large * 2
                        Label { anchors.centerIn: parent; text: parent.modelData }
                    }
                }
            }
        }
    }

    GallerySection {
        title: "FocusIndicator"
        description: qsTr("Pierścień state.focus o grubości focus.width w odstępie focus.gap od krawędzi. Odstęp zapewnia widoczność także na wypełnieniu akcentowym (R-05).")
        RowLayout {
            spacing: Theme.foundation.space.xxl
            Layout.margins: Theme.foundation.space.sm
            Repeater {
                model: [
                    { fill: "surface.raised", label: qsTr("na powierzchni") },
                    { fill: "accent.primary", label: qsTr("na akcencie") }
                ]
                delegate: Rectangle {
                    id: sample
                    required property var modelData
                    implicitWidth: Theme.foundation.size.large * 3
                    implicitHeight: Theme.foundation.size.standard
                    radius: Theme.foundation.radius.item
                    color: page.tools.value(Theme.colors, sample.modelData.fill)
                    Label {
                        anchors.centerIn: parent
                        text: sample.modelData.label
                        color: sample.modelData.fill === "accent.primary" ? Theme.colors.accent.foreground : Theme.colors.text.primary
                    }
                    FocusIndicator { targetRadius: sample.radius; active: true }
                }
            }
        }
    }

    GallerySection {
        title: "Separator"
        description: qsTr("Linia border.default o grubości border.width. Grupowanie powierzchnią ma pierwszeństwo przed separatorami.")
        Label { text: qsTr("Nad separatorem") }
        Separator { Layout.fillWidth: true }
        Label { text: qsTr("Pod separatorem") }
    }

    GallerySection {
        title: "Icon"
        description: qsTr("Ikony symboliczne z motywu ikon systemu, barwione tokenem (domyślnie text.primary), rozmiar size.icon. Icon nie zastępuje pełnokolorowych ikon aplikacji. Motyw ikon wybiera aplikacja.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.lg
            Repeater {
                model: ["go-home-symbolic", "folder-open-symbolic", "edit-find-symbolic", "document-save-symbolic",
                        "edit-delete-symbolic", "preferences-system-symbolic", "dialog-information-symbolic",
                        "dialog-warning-symbolic", "dialog-error-symbolic", "emblem-ok-symbolic"]
                delegate: ColumnLayout {
                    id: iconCell
                    required property string modelData
                    width: Theme.foundation.size.large * 4
                    spacing: Theme.foundation.space.xs
                    Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: iconCell.modelData
                        color: iconCell.modelData.startsWith("dialog-error") ? Theme.colors.status.error.value
                             : iconCell.modelData.startsWith("dialog-warning") ? Theme.colors.status.warning.value
                             : iconCell.modelData.startsWith("emblem-ok") ? Theme.colors.status.success.value
                             : Theme.colors.text.primary
                    }
                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: iconCell.modelData
                        font: Typography.caption.font
                        color: Theme.colors.text.secondary
                        elide: Text.ElideMiddle
                    }
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Odstępy (space.*)")
        Repeater {
            model: ["xs", "sm", "md", "lg", "xl", "xxl"]
            delegate: RowLayout {
                id: spaceRow
                required property string modelData
                readonly property int value: page.tools.value(Theme.foundation, "space." + spaceRow.modelData)
                spacing: Theme.foundation.space.md
                Label { Layout.preferredWidth: Theme.foundation.size.large * 2; text: "space." + spaceRow.modelData }
                Rectangle {
                    Layout.preferredWidth: spaceRow.value
                    Layout.preferredHeight: Theme.foundation.space.lg
                    color: Theme.colors.accent.primary
                    radius: Theme.foundation.border.width
                }
                Label { text: spaceRow.value + " px"; color: Theme.colors.text.secondary }
            }
        }
    }

    GallerySection {
        title: qsTr("Zaokrąglenia (radius.*) i wysokości (size.*)")
        description: qsTr("Wysokości kontrolek są minimalne: kontrolka rośnie z tekstem.")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.lg
            Repeater {
                model: ["item", "card", "surface"]
                delegate: Rectangle {
                    id: radiusSample
                    required property string modelData
                    width: Theme.foundation.size.large * 3
                    height: Theme.foundation.size.large * 2
                    radius: page.tools.value(Theme.foundation, "radius." + radiusSample.modelData)
                    color: Theme.colors.surface.raised
                    border.width: Theme.foundation.border.width
                    border.color: Theme.colors.border.default
                    Label {
                        anchors.centerIn: parent
                        text: "radius." + radiusSample.modelData + " = " + radiusSample.radius
                    }
                }
            }
            Repeater {
                model: ["compact", "standard", "large"]
                delegate: Rectangle {
                    id: sizeSample
                    required property string modelData
                    width: Theme.foundation.size.large * 3
                    height: page.tools.value(Theme.foundation, "size." + sizeSample.modelData)
                    radius: Theme.foundation.radius.item
                    color: Theme.colors.accent.subtle
                    border.width: Theme.foundation.border.width
                    border.color: Theme.colors.accent.primary
                    Label {
                        anchors.centerIn: parent
                        text: "size." + sizeSample.modelData + " = " + sizeSample.height
                        color: Theme.colors.accent.text
                    }
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Wszystkie Foundation Tokens")
        Flow {
            Layout.fillWidth: true
            spacing: Theme.foundation.space.sm
            Repeater {
                model: page.tools.leaves(Theme.foundation)
                delegate: Label {
                    required property string modelData
                    width: Theme.foundation.size.large * 6
                    text: modelData + " = " + page.tools.value(Theme.foundation, modelData)
                    elide: Text.ElideRight
                }
            }
        }
    }
}

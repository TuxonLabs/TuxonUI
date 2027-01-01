// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import TuxonUIGallery

// F. Appearance & Effects: colour mode, materials, effect preferences,
// reduced transparency and motion, environment diagnostics.
GalleryPage {
    id: page

    required property GalleryEffects galleryEffects

    description: qsTr("Ustawienia są lokalne dla Gallery i nie zmieniają wyglądu systemu. Możliwości środowiska są tu symulowane: Gallery nie rozmywa pulpitu.")

    GallerySection {
        title: qsTr("Motyw")
        SettingRow {
            label: qsTr("Tryb kolorów")
            description: qsTr("Systemowy: portal XDG, potem Qt, w razie braku preferencji motyw jasny.")
            Repeater {
                model: [
                    { label: qsTr("Jasny"), mode: Theme.Mode.Light },
                    { label: qsTr("Ciemny"), mode: Theme.Mode.Dark },
                    { label: qsTr("Systemowy"), mode: Theme.Mode.System }
                ]
                delegate: Button {
                    required property var modelData
                    text: modelData.label
                    checkable: true
                    autoExclusive: true
                    checked: Theme.mode === modelData.mode
                    onClicked: Theme.mode = modelData.mode
                }
            }
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Wynik: %1 · źródło: %2 · stan środowiska: %3")
                  .arg(Theme.resolvedScheme === Theme.Scheme.Dark ? qsTr("ciemny") : qsTr("jasny"))
                  .arg(Theme.source).arg(Theme.environmentStatus)
            wrapMode: Text.Wrap
        }
        Repeater {
            model: Theme.diagnostics
            delegate: Label {
                required property string modelData
                Layout.fillWidth: true
                text: "• " + modelData
                font: Typography.caption.font
                color: Theme.colors.text.secondary
                wrapMode: Text.Wrap
            }
        }
    }

    GallerySection {
        title: qsTr("Efekty i materiały")
        description: qsTr("Tinted pojawia się tylko wtedy, gdy użytkownik chce przezroczystości i środowisko ją jawnie zgłasza (ADAPTIVE-GLASS §6.1). W każdym innym przypadku powierzchnia jest Opaque. Full Glass jest poza M55.")
        SettingRow {
            label: qsTr("Efekty (preferencja)")
            ToggleButton { on: page.galleryEffects.effectsEnabled; onSwitched: on => page.galleryEffects.effectsEnabled = on }
        }
        SettingRow {
            label: qsTr("Przezroczystość (preferencja)")
            ToggleButton { on: page.galleryEffects.transparencyEnabled; onSwitched: on => page.galleryEffects.transparencyEnabled = on }
        }
        SettingRow {
            label: qsTr("Symulacja: środowisko zgłasza przezroczystość")
            description: qsTr("Bez zgłoszenia możliwość jest nieznana, a nieznana liczy się jako brak.")
            ToggleButton { on: page.galleryEffects.transparencyCapable; onSwitched: on => page.galleryEffects.transparencyCapable = on }
        }
        SettingRow {
            label: qsTr("Ograniczenie przezroczystości")
            description: qsTr("Wymusza Opaque.")
            ToggleButton { on: Effects.reducedTransparency; onSwitched: on => Effects.reducedTransparency = on }
        }
        Label {
            Layout.fillWidth: true
            text: qsTr("Przezroczystość dozwolona: %1").arg(Effects.transparencyAllowed ? qsTr("tak") : qsTr("nie"))
        }
        Label {
            Layout.fillWidth: true
            text: Effects.diagnostics
            font: Typography.caption.font
            color: Theme.colors.text.secondary
            wrapMode: Text.Wrap
        }

        // Window content under the surfaces, so that Tinted can be told apart.
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: materials.implicitHeight + 2 * Theme.foundation.space.lg
            radius: Theme.foundation.radius.card
            color: Theme.colors.background.secondary
            clip: true
            Row {
                anchors.fill: parent
                Repeater {
                    model: [Theme.colors.accent.primary, Theme.colors.status.success.value,
                            Theme.colors.status.warning.value, Theme.colors.status.error.value,
                            Theme.colors.status.info.value, Theme.colors.accent.subtle]
                    delegate: Rectangle {
                        required property color modelData
                        width: parent.width / 6
                        height: parent.height
                        color: modelData
                    }
                }
            }
            RowLayout {
                id: materials
                x: Theme.foundation.space.lg
                y: Theme.foundation.space.lg
                width: parent.width - 2 * Theme.foundation.space.lg
                spacing: Theme.foundation.space.lg
                Repeater {
                    model: [
                        { label: qsTr("Żądany Opaque"), material: Effects.Opaque },
                        { label: qsTr("Żądany Tinted"), material: Effects.Tinted }
                    ]
                    delegate: Surface {
                        id: sample
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: Theme.foundation.size.large * 3
                        material: modelData.material
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: Theme.foundation.space.xs
                            Label { Layout.alignment: Qt.AlignHCenter; text: sample.modelData.label }
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: sample.tinted ? qsTr("pokazany: Tinted (glass.surface)") : qsTr("pokazany: Opaque (surface.base)")
                            }
                        }
                    }
                }
            }
        }
    }

    GallerySection {
        title: qsTr("Ruch")
        SettingRow {
            label: qsTr("Ograniczenie ruchu")
            description: qsTr("Wyłącza przejścia kolorów i animacje popupów (motion.fast = %1 ms, wartość robocza).").arg(Theme.foundation.motion.fast)
            ToggleButton { on: Theme.reducedMotion; onSwitched: on => Theme.reducedMotion = on }
        }
    }
}

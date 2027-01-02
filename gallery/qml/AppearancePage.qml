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
            Switch { checked: page.galleryEffects.effectsEnabled; onToggled: page.galleryEffects.effectsEnabled = checked; Accessible.name: qsTr("Efekty (preferencja)") }
        }
        SettingRow {
            label: qsTr("Przezroczystość (preferencja)")
            Switch { checked: page.galleryEffects.transparencyEnabled; onToggled: page.galleryEffects.transparencyEnabled = checked; Accessible.name: qsTr("Przezroczystość (preferencja)") }
        }
        SettingRow {
            label: qsTr("Symulacja: środowisko zgłasza przezroczystość")
            description: qsTr("Bez zgłoszenia możliwość jest nieznana, a nieznana liczy się jako brak.")
            Switch { checked: page.galleryEffects.transparencyCapable; onToggled: page.galleryEffects.transparencyCapable = checked; Accessible.name: qsTr("Symulacja: środowisko zgłasza przezroczystość") }
        }
        SettingRow {
            label: qsTr("Ograniczenie przezroczystości")
            description: qsTr("Wymusza Opaque.")
            Switch { checked: Effects.reducedTransparency; onToggled: Effects.reducedTransparency = checked; Accessible.name: qsTr("Ograniczenie przezroczystości") }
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
                    // "clip" on the container cuts to its bounding box, not to its
                    // rounded shape: the outer stripes are rounded themselves on
                    // the outer side (a rectangle wider by the radius, clipped).
                    delegate: Item {
                        id: stripe
                        required property color modelData
                        readonly property real r: Theme.foundation.radius.card
                        readonly property bool atLeft: stripe.x < 1
                        readonly property bool atRight: stripe.x + stripe.width > stripe.parent.width - 1
                        width: parent.width / 6
                        height: parent.height
                        clip: true
                        Rectangle {
                            x: stripe.atLeft ? 0 : -stripe.r
                            width: stripe.width + (stripe.atLeft ? 0 : stripe.r) + (stripe.atRight ? 0 : stripe.r)
                            height: stripe.height
                            radius: stripe.atLeft || stripe.atRight ? stripe.r : 0
                            color: stripe.modelData
                        }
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
            Switch { checked: Theme.reducedMotion; onToggled: Theme.reducedMotion = checked; Accessible.name: qsTr("Ograniczenie ruchu") }
        }
    }
}

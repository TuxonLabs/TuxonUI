// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
import QtQuick
import QtQuick.Window
import Tuxon.UI

// TuxonUI foundation demo: themes, tokens, type roles, text scale, Surface
// materials, FocusIndicator, Separator and Icon. Only tokens, no colour literals.
Window {
    id: window

    required property DemoEffects demoEffects
    required property DemoTools demoTools

    readonly property string polish: "Zażółć gęślą jaźń — ĄĆĘŁŃÓŚŹŻ ąćęłńóśźż"
    readonly property var colorPaths: window.demoTools ? window.demoTools.leaves(Theme.colors) : []
    readonly property var foundationPaths: window.demoTools ? window.demoTools.leaves(Theme.foundation) : []

    component RoleSample: Text {
        required property string name
        required property var role
        width: parent ? parent.width : 0
        elide: Text.ElideRight
        text: name + " " + role.pixelSize + "/" + role.lineHeight + "/" + role.weight + " — " + window.polish
        color: Theme.colors.text.primary
        font: role.font
        lineHeight: role.lineHeight
        lineHeightMode: Text.FixedHeight
    }

    // Path and current value of every token; re-evaluated when the theme changes.
    readonly property var colorEntries: window.colorPaths.map(p => ({ path: p, value: window.lookup(Theme.colors, p) }))
    readonly property var foundationEntries: window.foundationPaths.map(p => ({ path: p, value: window.lookup(Theme.foundation, p) }))

    function lookup(root, path) {
        return path.split(".").reduce((node, key) => node[key], root)
    }

    width: 1100
    height: 1500
    visible: true
    title: "TuxonUI foundation demo"
    color: Theme.colors.background.primary

    Flickable {
        anchors.fill: parent
        contentHeight: page.implicitHeight + 2 * Theme.foundation.space.xl
        Column {
            id: page
            x: Theme.foundation.space.xl
            y: Theme.foundation.space.xl
            width: window.width - 2 * Theme.foundation.space.xl
            spacing: Theme.foundation.space.xl

            // ---- header and theme state ------------------------------------------
            Column {
                width: page.width
                spacing: Theme.foundation.space.xs
                Text {
                    text: "TuxonUI " + Theme.libraryVersion + " — foundation demo"
                    color: Theme.colors.text.primary
                    font: Typography.title.font
                    lineHeight: Typography.title.lineHeight
                    lineHeightMode: Text.FixedHeight
                }
                Text {
                    text: "Color tokens " + Theme.tokensVersion + " · Foundation tokens " + Theme.foundationTokensVersion
                          + " · font " + Typography.family + " (" + Typography.familyStatus + ")"
                    color: Theme.colors.text.secondary
                    font: Typography.caption.font
                    lineHeight: Typography.caption.lineHeight
                    lineHeightMode: Text.FixedHeight
                }
            }

            Section {
                title: "Theme"
                Row {
                    spacing: Theme.foundation.space.sm
                    DemoChip { text: "System"; checked: Theme.mode === Theme.Mode.System; onActivated: Theme.mode = Theme.Mode.System }
                    DemoChip { text: "Light"; checked: Theme.mode === Theme.Mode.Light; onActivated: Theme.mode = Theme.Mode.Light }
                    DemoChip { text: "Dark"; checked: Theme.mode === Theme.Mode.Dark; onActivated: Theme.mode = Theme.Mode.Dark }
                }
                Text {
                    width: page.width
                    wrapMode: Text.Wrap
                    text: "resolvedScheme: " + (Theme.resolvedScheme === Theme.Scheme.Dark ? "Dark" : "Light")
                          + " · source: " + Theme.source + " · environmentStatus: " + Theme.environmentStatus
                          + "\n" + Theme.diagnostics.join("\n")
                    color: Theme.colors.text.secondary
                    font: Typography.caption.font
                }
            }

            Section {
                title: "Text scale"
                Row {
                    spacing: Theme.foundation.space.sm
                    Repeater {
                        model: [1.0, 1.25, 1.5, 2.0]
                        DemoChip {
                            required property real modelData
                            text: Math.round(modelData * 100) + "%"
                            checked: Theme.textScale === modelData
                            onActivated: Theme.textScale = modelData
                        }
                    }
                }
            }

            Section {
                title: "Typography"
                RoleSample { name: "caption"; role: Typography.caption }
                RoleSample { name: "body"; role: Typography.body }
                RoleSample { name: "bodyLarge"; role: Typography.bodyLarge }
                RoleSample { name: "heading"; role: Typography.heading }
                RoleSample { name: "title"; role: Typography.title }
            }

            Section {
                title: "Surface materials"
                Row {
                    spacing: Theme.foundation.space.sm
                    DemoChip {
                        text: "Adapter: transparency capability"
                        checked: window.demoEffects.transparencyCapable
                        onActivated: window.demoEffects.transparencyCapable = !window.demoEffects.transparencyCapable
                    }
                    DemoChip {
                        text: "Reduced transparency"
                        checked: Effects.reducedTransparency
                        onActivated: Effects.reducedTransparency = !Effects.reducedTransparency
                    }
                }
                Text {
                    width: page.width
                    wrapMode: Text.Wrap
                    text: "transparencyAllowed: " + Effects.transparencyAllowed + " · " + Effects.diagnostics
                    color: Theme.colors.text.secondary
                    font: Typography.caption.font
                }
                Rectangle {
                    // a varied backdrop, so the difference between materials is visible
                    width: page.width
                    height: materials.implicitHeight + 2 * Theme.foundation.space.xl
                    radius: Theme.foundation.radius.card
                    color: Theme.colors.accent.subtle
                    Row {
                        id: materials
                        anchors.centerIn: parent
                        spacing: Theme.foundation.space.lg
                        Repeater {
                            model: [Effects.Opaque, Effects.Tinted]
                            Surface {
                                id: surf
                                required property int modelData
                                material: modelData
                                width: 300
                                height: surfaceLabel.implicitHeight + 2 * Theme.foundation.space.xl
                                Text {
                                    id: surfaceLabel
                                    anchors.centerIn: parent
                                    horizontalAlignment: Text.AlignHCenter
                                    text: "requested " + (surf.material === Effects.Tinted ? "Tinted" : "Opaque")
                                          + "\nshown " + (surf.tinted ? "Tinted" : "Opaque")
                                    color: Theme.colors.text.primary // the only text token allowed on Tinted (R-06)
                                    font: Typography.body.font
                                }
                            }
                        }
                    }
                }
            }

            Section {
                title: "FocusIndicator, Separator, Icon"
                Text {
                    width: page.width
                    wrapMode: Text.Wrap
                    text: "Press Tab: every demo toggle shows the FocusIndicator (focus.width " + Theme.foundation.focus.width
                          + ", gap " + Theme.foundation.focus.gap + ", state.focus)."
                    color: Theme.colors.text.secondary
                    font: Typography.body.font
                }
                Row {
                    spacing: Theme.foundation.space.lg
                    height: Theme.foundation.size.large
                    Rectangle {
                        width: 120
                        height: Theme.foundation.size.standard
                        radius: Theme.foundation.radius.item
                        color: Theme.colors.surface.raised
                        FocusIndicator { active: true; targetRadius: Theme.foundation.radius.item }
                    }
                    Separator { orientation: Qt.Vertical; height: Theme.foundation.size.standard }
                    Repeater {
                        model: ["go-home-symbolic", "document-open-symbolic", "edit-find-symbolic",
                                "preferences-system-symbolic", "dialog-information-symbolic"]
                        Icon { required property string modelData; name: modelData }
                    }
                    Icon { name: "dialog-warning-symbolic"; color: Theme.colors.status.warning.value }
                }
            }

            Section {
                title: "Colour tokens (" + window.colorPaths.length + ")"
                Flow {
                    width: page.width
                    spacing: Theme.foundation.space.sm
                    Repeater {
                        model: window.colorEntries
                        Row {
                            id: swatch
                            required property var modelData
                            width: 255
                            spacing: Theme.foundation.space.sm
                            Rectangle {
                                width: Theme.foundation.size.compact
                                height: Theme.foundation.size.compact
                                radius: Theme.foundation.radius.item
                                color: swatch.modelData.value
                                border.width: Theme.foundation.border.width
                                border.color: Theme.colors.border.subtle
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: swatch.modelData.path + "\n" + swatch.modelData.value
                                color: Theme.colors.text.primary
                                font: Typography.caption.font
                            }
                        }
                    }
                }
            }

            Section {
                title: "Foundation tokens (" + window.foundationPaths.length + ")"
                Flow {
                    width: page.width
                    spacing: Theme.foundation.space.xs
                    Repeater {
                        model: window.foundationEntries
                        Text {
                            id: entry
                            required property var modelData
                            width: 200
                            text: entry.modelData.path + " = " + entry.modelData.value
                            color: Theme.colors.text.primary
                            font: Typography.caption.font
                        }
                    }
                }
            }
        }
    }
}

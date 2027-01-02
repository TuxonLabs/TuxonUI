// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Components
import TuxonUIGallery

// TuxonUI Gallery window: navigation on the left, the page on the right.
// Every control comes from the TuxonUI style, every value from the tokens.
Window {
    id: window

    required property GalleryEffects galleryEffects
    required property GalleryTools tools
    property string startPage
    property string screenshotDir

    readonly property var pages: [
        { key: "overview", title: qsTr("Przegląd"), icon: "go-home-symbolic" },
        { key: "colors", title: qsTr("Kolory"), icon: "applications-graphics-symbolic" },
        { key: "typography", title: qsTr("Typografia"), icon: "format-text-bold-symbolic" },
        { key: "foundations", title: qsTr("Fundamenty"), icon: "view-grid-symbolic" },
        { key: "controls", title: qsTr("Kontrolki"), icon: "input-mouse-symbolic" },
        { key: "selection", title: qsTr("Wybór i dane"), icon: "view-list-symbolic" },
        { key: "navigation", title: qsTr("Nawigacja i okna"), icon: "view-paged-symbolic" },
        { key: "status", title: qsTr("Komunikaty i stany"), icon: "dialog-information-symbolic" },
        { key: "example", title: qsTr("Przykładowa aplikacja"), icon: "applications-system-symbolic" },
        { key: "appearance", title: qsTr("Wygląd i efekty"), icon: "preferences-color-symbolic" },
        { key: "scaling", title: qsTr("Skalowanie i dostępność"), icon: "preferences-desktop-accessibility-symbolic" }
    ]
    property int currentIndex: Math.max(0, window.pages.findIndex(p => p.key === window.startPage))

    width: 1280
    height: 860
    minimumWidth: 720
    minimumHeight: 480
    visible: true
    title: qsTr("TuxonUI Gallery")
    color: Theme.colors.background.primary

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Navigation
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: nav.implicitWidth + 2 * Theme.foundation.space.sm
            color: Theme.colors.background.secondary

            ColumnLayout {
                id: nav
                anchors.fill: parent
                anchors.margins: Theme.foundation.space.sm
                anchors.topMargin: Theme.foundation.space.lg
                spacing: Theme.foundation.space.xs

                Label {
                    visible: !sidebar.effectiveCompact
                    Layout.leftMargin: Theme.foundation.space.md
                    Layout.bottomMargin: Theme.foundation.space.sm
                    text: qsTr("TuxonUI Gallery")
                    font: Typography.heading.font
                    Accessible.role: Accessible.Heading
                }

                // The navigation is the library's NavigationSidebar (P1): one
                // Tab stop, arrows move the indication, Enter opens the page.
                // Below the window width threshold it shows icons only.
                NavigationSidebar {
                    id: sidebar
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    leftPadding: 0
                    rightPadding: 0
                    background: null
                    compactBelowWidth: 960
                    model: window.pages.map(p => ({ title: p.title, iconName: p.icon }))
                    Accessible.name: qsTr("Strony Gallery")
                    onActivated: index => window.currentIndex = index
                }
                // Keeps the sidebar in step when the page changes elsewhere
                // (--page, --screenshot): activation assigns currentIndex.
                Binding {
                    target: sidebar
                    property: "currentIndex"
                    value: window.currentIndex
                }

                Label {
                    visible: !sidebar.effectiveCompact
                    Layout.leftMargin: Theme.foundation.space.md
                    Layout.bottomMargin: Theme.foundation.space.sm
                    text: qsTr("TuxonUI %1").arg(Theme.libraryVersion)
                    font: Typography.caption.font
                    color: Theme.colors.text.secondary
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // Header: page title and the quick appearance settings.
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: Theme.foundation.space.xl
                Layout.bottomMargin: Theme.foundation.space.lg
                spacing: Theme.foundation.space.sm

                Label {
                    Layout.fillWidth: true
                    text: window.pages[window.currentIndex].title
                    font: Typography.title.font
                    elide: Text.ElideRight
                    Accessible.role: Accessible.Heading
                }
                // Colour scheme: the library's SegmentedControl (P1).
                SegmentedControl {
                    readonly property var modes: [Theme.Mode.Light, Theme.Mode.Dark, Theme.Mode.System]
                    model: [qsTr("Jasny"), qsTr("Ciemny"), qsTr("Systemowy")]
                    currentIndex: modes.indexOf(Theme.mode)
                    Accessible.name: qsTr("Motyw")
                    onActivated: index => Theme.mode = modes[index]
                }
            }

            Separator { Layout.fillWidth: true }

            ScrollView {
                id: scroller
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: availableWidth

                // Page canvas: the background of a full-page screenshot.
                Rectangle {
                    id: pageCanvas
                    width: scroller.availableWidth
                    implicitHeight: pageLoader.implicitHeight
                    color: Theme.colors.background.primary

                    Loader {
                        id: pageLoader
                        width: scroller.availableWidth
                        sourceComponent: [overview, colors, typography, foundations, controls, selection, navigation, status, example, appearance, scaling][window.currentIndex]
                        onLoaded: scroller.ScrollBar.vertical.position = 0
                    }
                }
            }
        }
    }

    Component { id: overview; OverviewPage { tools: window.tools } }
    Component { id: colors; ColorsPage { tools: window.tools } }
    Component { id: typography; TypographyPage {} }
    Component { id: foundations; FoundationsPage { tools: window.tools } }
    Component { id: controls; ControlsPage {} }
    Component { id: selection; SelectionPage {} }
    Component { id: navigation; NavigationPage {} }
    Component { id: status; StatusPage {} }
    Component { id: example; ExamplePage {} }
    Component { id: appearance; AppearancePage { galleryEffects: window.galleryEffects } }
    Component { id: scaling; ScalingPage { tools: window.tools } }

    // --screenshot DIR: every page in Light and Dark (the window and the whole
    // page), the controls page also at text scale 2.0, then quit. Offscreen images are regression references,
    // not a validation of the look on a real screen.
    readonly property var shots: {
        const out = []
        for (const mode of ["light", "dark"]) {
            for (let i = 0; i < window.pages.length; ++i)
                out.push({ index: i, mode: mode, scale: 1.0, name: window.pages[i].key + "-" + mode })
            out.push({ index: 4, mode: mode, scale: 2.0, name: "controls-" + mode + "-text200" })
        }
        return out
    }
    property int shot: -1

    Timer {
        id: shotTimer
        interval: 400
        onTriggered: {
            const s = window.shots[window.shot]
            const ok = window.tools.saveWindow(window, window.screenshotDir + "/" + s.name + ".png")
            if (!ok) {
                console.error("tuxonui-gallery: cannot save", s.name)
                window.tools.quit(2)
                return
            }
            // The whole page, also the part below the window.
            const path = window.screenshotDir + "/" + s.name + "-full.png"
            const started = pageCanvas.grabToImage(result => {
                if (!result.saveToFile(path)) {
                    console.error("tuxonui-gallery: cannot save", path)
                    window.tools.quit(2)
                    return
                }
                window.nextShot()
            })
            if (!started) {
                console.error("tuxonui-gallery: cannot grab the page", s.name)
                window.tools.quit(2)
            }
        }
    }

    function nextShot() {
        window.shot += 1
        if (window.shot >= window.shots.length) {
            Theme.textScale = 1.0
            window.tools.quit(0)
            return
        }
        const s = window.shots[window.shot]
        Theme.mode = s.mode === "light" ? Theme.Mode.Light : Theme.Mode.Dark
        Theme.textScale = s.scale
        window.currentIndex = s.index
        shotTimer.restart()
    }

    Component.onCompleted: {
        if (window.screenshotDir.length > 0) {
            Theme.reducedMotion = true
            window.nextShot()
        }
    }
}

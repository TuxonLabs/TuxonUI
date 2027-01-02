// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tuxon.UI
import Tuxon.UI.Components

// An example application composed only of P0 and P1 components and tokens:
// a service manager with navigation, a page header with search and actions,
// a filter, a table, details, messages, a confirmation dialog, a menu and
// the empty, loading and error states. The data are examples.
GalleryPage {
    id: page

    description: qsTr("Przykładowa aplikacja „Usługi” złożona wyłącznie z komponentów P0 i P1 oraz tokenów. Dane są przykładowe. Przejdź klawiszem Tab przez całość: nawigacja, wyszukiwanie, filtr, tabela, szczegóły.")

    ListModel {
        id: services
        ListElement { name: "Drukowanie (CUPS)"; state: "running"; memory: 24 }
        ListElement { name: "Bluetooth"; state: "stopped"; memory: 0 }
        ListElement { name: "Kopie zapasowe"; state: "warning"; memory: 112 }
        ListElement { name: "Synchronizacja czasu"; state: "running"; memory: 6 }
        ListElement { name: "Udostępnianie plików"; state: "failed"; memory: 0 }
        ListElement { name: "Zarządzanie energią"; state: "running"; memory: 18 }
    }

    // Rows shown after the filter and the search.
    property var visibleRows: {
        const out = []
        const query = search.text.toLowerCase()
        for (let i = 0; i < services.count; ++i) {
            const row = services.get(i)
            if (query.length > 0 && row.name.toLowerCase().indexOf(query) < 0)
                continue
            if (filter.currentIndex === 1 && row.state !== "running")
                continue
            if (filter.currentIndex === 2 && row.state === "running")
                continue
            out.push(i)
        }
        return out
    }
    property int selectedRow: 0
    property bool loading: false
    property bool offline: false

    function stateText(state: string): string {
        switch (state) {
        case "running": return qsTr("Działa")
        case "stopped": return qsTr("Zatrzymana")
        case "warning": return qsTr("Wymaga uwagi")
        case "failed": return qsTr("Błąd")
        }
        return qsTr("Nieznany")
    }
    function stateType(state: string): int {
        switch (state) {
        case "running": return StatusIndicator.Success
        case "warning": return StatusIndicator.Warning
        case "failed": return StatusIndicator.Error
        }
        return StatusIndicator.Neutral
    }

    Timer {
        id: refreshTimer
        interval: 1200
        onTriggered: page.loading = false
    }

    Item {
        // The application window: its own background and border within the
        // page. A Rectangle paints its border under its children and "clip"
        // cuts to the bounding box, not to the rounded shape, so content that
        // reaches a corner (the sidebar) covered the arc of the border. The
        // border is therefore a separate layer above the content, and the
        // sidebar background follows the inner edge of the border.
        id: appWindow
        Layout.fillWidth: true
        Layout.preferredHeight: 640
        readonly property real innerRadius: Theme.foundation.radius.card - Theme.foundation.border.width

        Rectangle {
            anchors.fill: parent
            color: Theme.colors.background.primary
            radius: Theme.foundation.radius.card
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: Theme.foundation.border.width
            spacing: 0

            NavigationSidebar {
                id: appNav
                Layout.fillHeight: true
                // The same background.secondary, rounded only on the window
                // side (concentric with the border), square towards the content.
                background: Item {
                    clip: true
                    Rectangle {
                        width: parent.width + appWindow.innerRadius
                        height: parent.height
                        x: appNav.mirrored ? -appWindow.innerRadius : 0
                        radius: appWindow.innerRadius
                        color: Theme.colors.background.secondary
                    }
                }
                title: qsTr("Usługi systemowe")
                currentIndex: 1
                compactBelowWidth: 1100
                model: [
                    { title: qsTr("Przegląd"), iconName: "go-home-symbolic" },
                    { title: qsTr("Usługi"), iconName: "system-run-symbolic" },
                    { title: qsTr("Dzienniki"), iconName: "document-open-recent-symbolic" },
                    { title: qsTr("Ustawienia"), iconName: "preferences-system-symbolic" }
                ]
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: Theme.foundation.space.xl
                spacing: Theme.foundation.space.lg

                PageHeader {
                    Layout.fillWidth: true
                    title: qsTr("Usługi")
                    subtitle: qsTr("%1 z %2 usług działa").arg(page.visibleRows.filter(i => services.get(i).state === "running").length).arg(services.count)
                    Button {
                        text: qsTr("Odśwież")
                        icon.name: "view-refresh-symbolic"
                        onClicked: {
                            page.loading = true
                            refreshTimer.restart()
                        }
                    }
                    ToolButton {
                        id: moreButton
                        text: qsTr("Więcej działań")
                        icon.name: "view-more-symbolic"
                        display: AbstractButton.IconOnly
                        onClicked: moreMenu.popup(moreButton, 0, moreButton.height + Theme.foundation.space.xs)
                    }
                }

                InfoBanner {
                    Layout.fillWidth: true
                    visible: !page.offline
                    type: InfoBanner.Warning
                    title: qsTr("Kopie zapasowe wymagają uwagi")
                    text: qsTr("Ostatnia kopia nie została ukończona. Sprawdź miejsce na dysku docelowym.")
                    actionText: qsTr("Pokaż szczegóły")
                    closable: true
                    closeButtonText: qsTr("Zamknij komunikat")
                    onActionTriggered: page.selectedRow = 2
                    onClosed: visible = false
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.foundation.space.md
                    SearchField {
                        id: search
                        Layout.fillWidth: true
                        Layout.maximumWidth: 360
                        placeholderText: qsTr("Szukaj usług")
                        clearButtonText: qsTr("Wyczyść")
                        onMoveToResults: table.forceActiveFocus(Qt.TabFocusReason)
                    }
                    SegmentedControl {
                        id: filter
                        model: [qsTr("Wszystkie"), qsTr("Działające"), qsTr("Inne")]
                        Accessible.name: qsTr("Filtr usług")
                    }
                    Item { Layout.fillWidth: true }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Theme.foundation.space.lg

                    // Table, or one of the states.
                    Surface {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.foundation.radius.card

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.foundation.space.sm
                            spacing: 0
                            visible: !page.loading && !page.offline && page.visibleRows.length > 0

                            ListHeader {
                                id: header
                                Layout.fillWidth: true
                                ascendingText: qsTr("sortowanie rosnąco")
                                descendingText: qsTr("sortowanie malejąco")
                                ListHeaderColumn { title: qsTr("Nazwa") }
                                ListHeaderColumn { title: qsTr("Stan"); preferredWidth: 160 }
                                ListHeaderColumn { title: qsTr("Pamięć"); preferredWidth: 90 }
                            }
                            ListView {
                                id: table
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                model: page.visibleRows
                                keyNavigationEnabled: true
                                currentIndex: Math.max(0, page.visibleRows.indexOf(page.selectedRow))
                                Accessible.name: qsTr("Lista usług")
                                ScrollBar.vertical: ScrollBar {}
                                delegate: ItemDelegate {
                                    id: row
                                    required property int modelData
                                    required property int index
                                    readonly property var service: services.get(modelData)
                                    width: ListView.view.width
                                    highlighted: page.selectedRow === modelData
                                    text: service.name
                                    Accessible.name: service.name + ", " + page.stateText(service.state)
                                    onClicked: page.selectedRow = modelData
                                    contentItem: Item {
                                        implicitHeight: Math.max(nameLabel.implicitHeight, status.implicitHeight)
                                        Label {
                                            id: nameLabel
                                            x: header.columnX(0) - row.leftPadding + Theme.foundation.space.md
                                            width: header.columnWidth(0) - 2 * Theme.foundation.space.md
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: row.service.name
                                            elide: Text.ElideRight
                                        }
                                        StatusIndicator {
                                            id: status
                                            x: header.columnX(1) - row.leftPadding + Theme.foundation.space.md
                                            width: header.columnWidth(1) - 2 * Theme.foundation.space.md
                                            anchors.verticalCenter: parent.verticalCenter
                                            type: page.stateType(row.service.state)
                                            text: page.stateText(row.service.state)
                                        }
                                        Label {
                                            x: header.columnX(2) - row.leftPadding + Theme.foundation.space.md
                                            width: header.columnWidth(2) - 2 * Theme.foundation.space.md
                                            anchors.verticalCenter: parent.verticalCenter
                                            horizontalAlignment: Text.AlignRight
                                            text: row.service.memory > 0 ? qsTr("%1 MB").arg(row.service.memory) : "—"
                                            color: Theme.colors.text.secondary
                                        }
                                    }
                                }
                                Keys.onReturnPressed: page.selectedRow = page.visibleRows[currentIndex]
                            }
                        }

                        EmptyState {
                            anchors.fill: parent
                            anchors.margins: Theme.foundation.space.lg
                            visible: !page.loading && !page.offline && page.visibleRows.length === 0
                            iconName: "edit-find-symbolic"
                            title: qsTr("Brak wyników")
                            description: qsTr("Żadna usługa nie pasuje do „%1”.").arg(search.text)
                            actionText: qsTr("Wyczyść wyszukiwanie")
                            onActionTriggered: search.clear()
                        }
                        LoadingState {
                            anchors.fill: parent
                            running: page.loading
                            text: qsTr("Odświeżanie listy usług…")
                        }
                        ErrorState {
                            anchors.fill: parent
                            anchors.margins: Theme.foundation.space.lg
                            visible: page.offline && !page.loading
                            title: qsTr("Nie można odczytać usług")
                            description: qsTr("Menedżer usług nie odpowiada.")
                            actionText: qsTr("Spróbuj ponownie")
                            onActionTriggered: {
                                page.offline = false
                                page.loading = true
                                refreshTimer.restart()
                            }
                        }
                    }

                    // Details of the selected service.
                    Card {
                        id: details
                        readonly property var service: services.get(page.selectedRow)
                        Layout.preferredWidth: 300
                        Layout.alignment: Qt.AlignTop
                        title: details.service.name
                        description: qsTr("Usługa systemowa")

                        StatusIndicator {
                            type: page.stateType(details.service.state)
                            text: page.stateText(details.service.state)
                        }
                        Label {
                            text: qsTr("Użycie pamięci")
                            color: Theme.colors.text.secondary
                        }
                        ProgressBar {
                            Layout.fillWidth: true
                            from: 0
                            to: 128
                            value: details.service.memory
                            Accessible.name: qsTr("Użycie pamięci")
                        }
                        Switch {
                            text: qsTr("Uruchamiaj przy starcie")
                            checked: details.service.state !== "stopped"
                        }
                        RowLayout {
                            spacing: Theme.foundation.space.sm
                            Button {
                                text: qsTr("Uruchom ponownie")
                                enabled: details.service.state !== "stopped"
                            }
                            Button {
                                text: qsTr("Zatrzymaj")
                                enabled: details.service.state === "running" || details.service.state === "warning"
                                DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole
                                onClicked: stopDialog.open()
                            }
                        }
                    }
                }
            }
        }

        // The border above the content: no corner can be covered.
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            radius: Theme.foundation.radius.card
            border.width: Theme.foundation.border.width
            border.color: Theme.colors.border.default
        }
    }

    Menu {
        id: moreMenu
        Action { text: qsTr("&Eksportuj listę…") }
        MenuItem { text: qsTr("Pokaż usługi &ukryte"); checkable: true }
        MenuSeparator {}
        Action {
            text: qsTr("&Symuluj błąd połączenia")
            onTriggered: page.offline = true
        }
    }

    // The dialogs are shown on Overlay.overlay; their holder is not laid out
    // (an invisible item takes no place in the page layout).
    Item {
        visible: false

        Dialog {
            id: stopDialog
            parent: Overlay.overlay
            anchors.centerIn: parent
            width: Math.min(440, parent.width - 2 * Theme.foundation.space.xl)
            modal: true
            title: qsTr("Zatrzymać „%1”?").arg(details.service.name)
            Label {
                width: parent.width
                wrapMode: Text.Wrap
                text: qsTr("Programy korzystające z tej usługi mogą przestać działać.")
            }
            footer: DialogButtonBox {
                Button { text: qsTr("Zatrzymaj"); DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole }
                Button { text: qsTr("Anuluj"); DialogButtonBox.buttonRole: DialogButtonBox.RejectRole }
            }
            // A DestructiveRole button emits discarded() (and closes the dialog).
            onDiscarded: services.setProperty(page.selectedRow, "state", "stopped")
        }
    }
}

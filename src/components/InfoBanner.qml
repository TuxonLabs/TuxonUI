// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Tuxon.UI
import Tuxon.UI.impl
import Tuxon.UI.Style

// InfoBanner: a message on a page (COMPONENTS-P1.md §17). Background
// status.<type>.surface, a bar at the start edge and a glyph in
// status.<type>.value; title and text in the "body" role, text.primary; the
// title is a line of its own. The type is also shown by the glyph's shape and
// by the text, not by colour alone. Long texts wrap.
Rectangle {
    id: banner

    enum Type { Info, Success, Warning, Error }

    property int type: InfoBanner.Info
    property string title
    property string text
    property string actionText
    property bool closable: false
    // Accessible name of the close button.
    property string closeButtonText: qsTr("Close")

    signal actionTriggered()
    signal closed()

    readonly property string _tuxonStatus: banner.type === InfoBanner.Success ? "success"
        : banner.type === InfoBanner.Warning ? "warning"
        : banner.type === InfoBanner.Error ? "error" : "info"
    readonly property color _tuxonValue: {
        const s = Theme.colors.status
        switch (banner.type) {
        case InfoBanner.Success: return s.success.value
        case InfoBanner.Warning: return s.warning.value
        case InfoBanner.Error: return s.error.value
        }
        return s.info.value
    }

    implicitWidth: row.implicitWidth + 2 * Theme.foundation.space.md + Theme.foundation.space.xs
    implicitHeight: row.implicitHeight + 2 * Theme.foundation.space.md
    radius: Theme.foundation.radius.item
    color: {
        const s = Theme.colors.status
        switch (banner.type) {
        case InfoBanner.Success: return s.success.surface
        case InfoBanner.Warning: return s.warning.surface
        case InfoBanner.Error: return s.error.surface
        }
        return s.info.surface
    }

    Accessible.role: banner.type === InfoBanner.Warning || banner.type === InfoBanner.Error
                     ? Accessible.AlertMessage : Accessible.StaticText
    Accessible.name: banner.title.length > 0 ? banner.title + ". " + banner.text : banner.text

    // Announcement (COMPONENTS-P1.md §17): a Warning or Error banner is
    // announced once when it really appears (visible in a shown window) or
    // when its type or message changes while shown. Theme, scale and layout
    // changes do not touch the key, so they announce nothing; a hidden
    // banner is announced again when it reappears. The announcement does not
    // move focus. Changes made together (one event-loop pass) are coalesced
    // into one announcement by a zero-interval timer.
    readonly property bool _tuxonAlert: banner.type === InfoBanner.Warning || banner.type === InfoBanner.Error
    readonly property bool _tuxonShown: banner.visible && banner.Window.visibility !== Window.Hidden
    readonly property string _tuxonAnnouncement: banner._tuxonAlert && banner._tuxonShown
                                                 && banner.Accessible.name.length > 0
                                                 ? banner.type + "\n" + banner.Accessible.name : ""
    property string _tuxonAnnounced

    function _tuxonAnnounce() {
        const key = banner._tuxonAnnouncement
        if (key === banner._tuxonAnnounced)
            return
        banner._tuxonAnnounced = key
        if (key.length > 0)
            banner.Accessible.announce(banner.Accessible.name, banner.type === InfoBanner.Error
                                       ? Accessible.AnnouncementPoliteness.Assertive
                                       : Accessible.AnnouncementPoliteness.Polite)
    }
    on_TuxonAnnouncementChanged: announceTimer.restart()
    Component.onCompleted: announceTimer.restart()
    Timer {
        id: announceTimer
        interval: 0
        onTriggered: banner._tuxonAnnounce()
    }

    // Bar at the start edge.
    Rectangle {
        width: Theme.foundation.space.xs
        height: parent.height - 2 * Theme.foundation.space.sm
        y: Theme.foundation.space.sm
        x: banner.LayoutMirroring.enabled ? parent.width - width - Theme.foundation.space.xs : Theme.foundation.space.xs
        radius: width / 2
        color: banner._tuxonValue
    }

    RowLayout {
        id: row
        x: Theme.foundation.space.md + (banner.LayoutMirroring.enabled ? 0 : Theme.foundation.space.xs)
        y: Theme.foundation.space.md
        width: banner.width - 2 * Theme.foundation.space.md - Theme.foundation.space.xs
        spacing: Theme.foundation.space.md

        StatusGlyph {
            status: banner._tuxonStatus
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: Math.max(0, (Typography.body.lineHeight - Theme.foundation.size.icon) / 2)
        }
        ColumnLayout {
            spacing: Theme.foundation.space.xs
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            Label {
                visible: banner.title.length > 0
                text: banner.title
                wrapMode: Text.Wrap
                Accessible.ignored: true
                Layout.fillWidth: true
            }
            Label {
                visible: banner.text.length > 0
                text: banner.text
                wrapMode: Text.Wrap
                Accessible.ignored: true
                Layout.fillWidth: true
            }
        }
        Button {
            visible: banner.actionText.length > 0
            text: banner.actionText
            Layout.alignment: Qt.AlignVCenter
            onClicked: banner.actionTriggered()
        }
        ToolButton {
            id: closeButton
            visible: banner.closable
            text: banner.closeButtonText
            display: T.AbstractButton.IconOnly
            Layout.alignment: Qt.AlignTop
            contentItem: Item {
                Glyph {
                    anchors.centerIn: parent
                    kind: "cross"
                    color: Theme.colors.text.primary
                }
            }
            onClicked: banner.closed()
        }
    }
}

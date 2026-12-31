// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import Tuxon.UI

// Internal content of buttons and delegates (not API): an icon from the
// icon theme (or an image URL) and a label, arranged by AbstractButton.display.
Item {
    id: root

    StyleMetrics { id: metrics }

    property string text
    property font font
    property color color
    // Colour of a theme icon; by default the label colour.
    property color iconColor: root.color
    property string iconName
    // Image URL (icon.source) as text; used when no theme name is given.
    property string iconSource
    property real iconSize: Theme.foundation.size.icon
    // AbstractButton.display: 0 IconOnly, 1 TextOnly, 2 TextBesideIcon, 3 TextUnderIcon.
    property int display: 2
    property real spacing: Theme.foundation.space.sm
    property bool mirrored: false
    // Qt.AlignHCenter for buttons, Qt.AlignLeft for list rows.
    property int alignment: Qt.AlignHCenter

    readonly property bool hasIcon: root.iconName.length > 0 || root.iconSource.length > 0
    readonly property bool showIcon: root.hasIcon && root.display !== 1
    readonly property bool showText: root.text.length > 0 && (root.display !== 0 || !root.hasIcon)
    readonly property bool under: root.display === 3
    readonly property real gap: root.showIcon && root.showText ? root.spacing : 0

    implicitWidth: root.under
                   ? Math.max(root.showIcon ? root.iconSize : 0, root.showText ? label.implicitWidth : 0)
                   : (root.showIcon ? root.iconSize : 0) + root.gap + (root.showText ? label.implicitWidth : 0)
    implicitHeight: root.under
                    ? (root.showIcon ? root.iconSize : 0) + root.gap + (root.showText ? label.implicitHeight : 0)
                    : Math.max(root.showIcon ? root.iconSize : 0, root.showText ? label.implicitHeight : 0)

    // Left edge of the content block inside the available width.
    readonly property real blockX: root.alignment === Qt.AlignHCenter
                                   ? Math.max(0, (root.width - root.implicitWidth) / 2)
                                   : (root.mirrored ? Math.max(0, root.width - root.implicitWidth) : 0)
    readonly property real blockY: Math.max(0, (root.height - root.implicitHeight) / 2)

    Icon {
        id: themed
        visible: root.showIcon && root.iconName.length > 0
        name: root.iconName
        color: root.iconColor
        width: root.iconSize
        height: root.iconSize
        x: root.under ? (root.width - width) / 2
                      : (root.mirrored ? root.blockX + root.implicitWidth - width : root.blockX)
        y: root.under ? root.blockY : (root.height - height) / 2
    }

    Image {
        visible: root.showIcon && root.iconName.length === 0
        source: root.iconName.length === 0 ? root.iconSource : ""
        sourceSize.width: root.iconSize
        sourceSize.height: root.iconSize
        width: root.iconSize
        height: root.iconSize
        fillMode: Image.PreserveAspectFit
        x: themed.x
        y: themed.y
    }

    Text {
        id: label
        visible: root.showText
        text: root.text
        font: root.font
        color: root.color
        lineHeightMode: Text.FixedHeight
        lineHeight: metrics.lineHeightFor(root.font.pixelSize)
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: root.alignment === Qt.AlignHCenter ? Text.AlignHCenter : Text.AlignLeft
        elide: root.mirrored ? Text.ElideLeft : Text.ElideRight
        // Width left for the label; it elides when the control is narrower than its content.
        readonly property real room: root.under ? root.width
                                                : root.width - (root.showIcon ? root.iconSize + root.gap : 0)
        width: Math.min(implicitWidth, Math.max(0, room))
        x: root.under ? (root.width - width) / 2
                      : (root.mirrored ? root.blockX : root.blockX + (root.showIcon ? root.iconSize + root.gap : 0))
        y: root.under ? root.blockY + (root.showIcon ? root.iconSize + root.gap : 0)
                      : (root.height - height) / 2
    }
}

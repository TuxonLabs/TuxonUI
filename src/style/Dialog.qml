// SPDX-FileCopyrightText: 2027 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later

import QtQuick
import QtQuick.Templates as T
import Tuxon.UI

// Dialog of Tuxon.UI.Style (COMPONENTS-P1.md §7). surface.overlay with
// border.default and radius.surface, no shadow (VB-TBD-05); a modal dialog
// dims the content with surface.scrim (Color System 1.4, D-27). The title is
// the "heading" role. The dialog takes the focus; after it opens without a
// focused field, the focus goes to the safe button (RejectRole or NoRole:
// Cancel, No, Close), otherwise to the first button. Escape rejects; a press
// outside does not close the dialog.
T.Dialog {
    id: control

    StyleMetrics { id: metrics }

    font: Typography.body.font
    focus: true
    closePolicy: T.Popup.CloseOnEscape
    padding: Theme.foundation.space.xl
    topPadding: Theme.foundation.space.md
    bottomPadding: Theme.foundation.space.md

    // The widest of content, title and buttons; the height stacks the title,
    // the content and the buttons (each part with spacing when present).
    readonly property real _tuxonHeaderPart: implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0
    readonly property real _tuxonFooterPart: implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0
    implicitWidth: Math.max(leftPadding + contentWidth + rightPadding,
                            implicitHeaderWidth, implicitFooterWidth,
                            leftInset + implicitBackgroundWidth + rightInset)
    implicitHeight: Math.max(_tuxonHeaderPart + topPadding + contentHeight + bottomPadding + _tuxonFooterPart,
                             topInset + implicitBackgroundHeight + bottomInset)

    // The safe button of the footer, else its first button.
    function _tuxonSafeButton(): Item {
        const box = control.footer as T.DialogButtonBox
        if (!box)
            return null
        let first = null
        const buttons = box.contentChildren
        for (let i = 0; i < buttons.length; ++i) {
            const button = buttons[i] as T.AbstractButton
            if (!button || !button.visible || !button.enabled)
                continue
            if (!first)
                first = button
            const role = button.T.DialogButtonBox.buttonRole
            if (role === T.DialogButtonBox.RejectRole || role === T.DialogButtonBox.NoRole)
                return button
        }
        return first
    }
    function _tuxonFocusInContent(): bool {
        let item = control.contentItem ? control.contentItem.Window.activeFocusItem : null
        while (item) {
            if (item === control.contentItem)
                return true
            item = item.parent
        }
        return false
    }
    onOpened: {
        if (control._tuxonFocusInContent())
            return
        const button = control._tuxonSafeButton()
        if (!button)
            return
        // A reopened dialog restores the focus to the same button with
        // another reason; move it away first so that the keyboard focus ring
        // is shown every time the dialog opens.
        // (The dialog's focus scope is already active here, so giving the
        // content the focus within the scope moves the active focus to it.)
        if (button.activeFocus)
            control.contentItem.focus = true
        button.forceActiveFocus(Qt.TabFocusReason)
    }

    enter: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.foundation.motion.fast }
    }
    exit: Transition {
        enabled: !Theme.reducedMotion
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.foundation.motion.fast }
    }

    background: Rectangle {
        radius: Theme.foundation.radius.surface
        color: Theme.colors.surface.overlay
        border.width: Theme.foundation.border.width
        border.color: Theme.colors.border.default
    }

    // One elided line in a control of fixed height: the height does not
    // depend on the width (a negative width while the dialog is created would
    // otherwise make a binding loop through the layout of the text).
    header: T.Control {
        visible: control.title.length > 0
        padding: Theme.foundation.space.xl
        bottomPadding: 0
        implicitWidth: implicitContentWidth + leftPadding + rightPadding
        implicitHeight: metrics.lineHeightFor(Typography.heading.pixelSize) + topPadding + bottomPadding

        contentItem: T.Label {
            text: control.title
            font: Typography.heading.font
            color: Theme.colors.text.primary
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            lineHeightMode: Text.FixedHeight
            lineHeight: metrics.lineHeightFor(Typography.heading.pixelSize)
            Accessible.role: Accessible.Heading
            Accessible.name: control.title
        }
    }

    footer: DialogButtonBox {
        visible: count > 0
    }

    // Modal: surface.scrim (D-27). Modeless: no dimming.
    T.Overlay.modal: Rectangle {
        color: Theme.colors.surface.scrim
    }
    T.Overlay.modeless: Item {}
}

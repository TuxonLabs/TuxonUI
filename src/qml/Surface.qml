// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
import QtQuick

// Surface: a background in one of the M55 materials (ARCHITECTURE §7, D09).
// Opaque is always available and is the fallback. Tinted is used only when it
// is requested and Effects.transparencyAllowed; on Tinted only text.primary
// may be used (R-06), see `tinted`.
Rectangle {
    id: root

    // Requested material: Effects.Opaque (default) or Effects.Tinted.
    property int material: Effects.Opaque
    // Material actually shown.
    readonly property int resolvedMaterial: root.material === Effects.Tinted && Effects.transparencyAllowed
                                            ? Effects.Tinted : Effects.Opaque
    readonly property bool tinted: root.resolvedMaterial === Effects.Tinted

    radius: Theme.foundation.radius.surface
    color: root.tinted ? Theme.colors.glass.surface : Theme.colors.surface.base
    border.width: root.tinted ? Theme.foundation.border.width : 0
    border.color: Theme.colors.glass.border
}

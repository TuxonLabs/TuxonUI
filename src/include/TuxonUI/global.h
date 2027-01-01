// SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
//
// SPDX-License-Identifier: LGPL-3.0-or-later
#pragma once

#include <QtCore/qglobal.h>

#if defined(TUXONUI_LIBRARY)
#  define TUXONUI_EXPORT Q_DECL_EXPORT
#else
#  define TUXONUI_EXPORT Q_DECL_IMPORT
#endif

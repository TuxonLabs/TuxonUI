# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
"""Tuxon token tooling.

The generator has two independent stages:

1. ``model``: read and validate the JSON sources (Color System, Foundation
   Tokens) into a technology-independent intermediate model;
2. ``emitters``: turn that model into one output format.

Only the C++ emitter used by the TuxonUI library exists today. Further
emitters (for example GTK CSS or a Qt Widgets palette) are added to
``EMITTERS`` without changing stage 1.
"""

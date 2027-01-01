# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Foundation demo: a separate project that uses an INSTALLED TuxonUI, e.g.
#   cmake -S examples/foundation-demo -B build-demo -DCMAKE_PREFIX_PATH=<prefix>
cmake_minimum_required(VERSION 3.21)
project(tuxonui_foundation_demo LANGUAGES CXX)
find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Quick)
find_package(TuxonUI 0.1 REQUIRED)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(tuxonui-foundation-demo main.cpp)
qt_add_qml_module(tuxonui-foundation-demo
    URI FoundationDemo
    VERSION 1.0
    SOURCES demotypes.h
    QML_FILES Main.qml DemoChip.qml Section.qml
    NO_RESOURCE_TARGET_PATH
    IMPORT_PATH ${TuxonUI_QML_IMPORT_DIR})
target_link_libraries(tuxonui-foundation-demo PRIVATE Qt6::Gui Qt6::Quick TuxonUI::TuxonUI)
# The demo is not deployed: no qmlimportscanner deployment scan (it would look
# for static plugin targets that a shared Qt does not define).
set_target_properties(tuxonui-foundation-demo PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN TRUE)

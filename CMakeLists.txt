# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
cmake_minimum_required(VERSION 3.21)
project(TuxonUI VERSION 0.1.0 DESCRIPTION "Tuxon user interface library" LANGUAGES CXX)

if(DEFINED BUILD_SHARED_LIBS AND NOT BUILD_SHARED_LIBS)
    message(FATAL_ERROR "TuxonUI is built only as a shared library (ARCHITECTURE §5.3)")
endif()

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 QuickTemplates2 DBus)
qt_standard_project_setup(REQUIRES 6.8)
find_package(Python3 3.11 REQUIRED COMPONENTS Interpreter)
include(GNUInstallDirs)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(TUXONUI_BUILD_TESTS "Build the tests" ON)
set(TUXONUI_QML_INSTALL_DIR "${CMAKE_INSTALL_LIBDIR}/qml" CACHE STRING
    "QML import directory, relative to the prefix (Debian: lib/<multiarch>/qt6/qml)")

set(TUXONUI_COLOR_TOKENS ${PROJECT_SOURCE_DIR}/docs/design-language/color/tokens/tuxon-color-tokens-1.4.json)
set(TUXONUI_FOUNDATION_TOKENS ${PROJECT_SOURCE_DIR}/docs/design-language/foundation/tuxon-foundation-tokens-1.0.json)

add_subdirectory(src)

if(TUXONUI_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

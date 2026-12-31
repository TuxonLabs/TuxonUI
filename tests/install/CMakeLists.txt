# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# Consumer of an installed TuxonUI: find_package, public headers, linking.
cmake_minimum_required(VERSION 3.21)
project(tuxonui_install_check LANGUAGES CXX)
find_package(TuxonUI 0.1 REQUIRED)
find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Qml Quick)
add_executable(install_check install_check.cpp)
target_link_libraries(install_check PRIVATE TuxonUI::TuxonUI Qt6::Qml)

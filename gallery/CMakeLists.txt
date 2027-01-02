# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
# TuxonUI Gallery: a separate application that uses an INSTALLED TuxonUI and
# its Qt Quick Controls style. It has no controls, tokens or colours of its own.
#   cmake -S gallery -B build-gallery -DCMAKE_PREFIX_PATH=<prefix> -DCMAKE_INSTALL_PREFIX=<prefix>
cmake_minimum_required(VERSION 3.21)
project(tuxonui_gallery VERSION 0.1.0 LANGUAGES CXX)
find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Quick)
find_package(TuxonUI 0.1 REQUIRED)
qt_standard_project_setup(REQUIRES 6.8)
include(GNUInstallDirs)

qt_add_executable(tuxonui-gallery src/main.cpp)
qt_add_qml_module(tuxonui-gallery
    URI TuxonUIGallery
    VERSION 1.0
    SOURCES src/galleryeffects.h src/gallerytools.h
    QML_FILES
        qml/Main.qml
        qml/GalleryPage.qml
        qml/GallerySection.qml
        qml/SettingRow.qml
        qml/TextScaleButtons.qml
        qml/StateNote.qml
        qml/OverviewPage.qml
        qml/ColorsPage.qml
        qml/TypographyPage.qml
        qml/FoundationsPage.qml
        qml/ControlsPage.qml
        qml/SelectionPage.qml
        qml/NavigationPage.qml
        qml/StatusPage.qml
        qml/ExamplePage.qml
        qml/AppearancePage.qml
        qml/ScalingPage.qml
    IMPORT_PATH ${TuxonUI_QML_IMPORT_DIR})
target_include_directories(tuxonui-gallery PRIVATE src)
target_link_libraries(tuxonui-gallery PRIVATE Qt6::Gui Qt6::Quick TuxonUI::TuxonUI)
# Gallery finds the TuxonUI QML modules where TuxonUI is installed, also in a
# private prefix, without QML_IMPORT_PATH.
target_compile_definitions(tuxonui-gallery PRIVATE
    TUXONUI_GALLERY_QML_IMPORT_DIR="${TuxonUI_QML_IMPORT_DIR}"
    TUXONUI_GALLERY_VERSION="${PROJECT_VERSION}")
# Not deployed with Qt: no qmlimportscanner scan for static plugins.
set_target_properties(tuxonui-gallery PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN TRUE)
install(TARGETS tuxonui-gallery RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})

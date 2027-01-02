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
# private prefix, without QML_IMPORT_PATH. Empty: nothing is compiled in and
# the default Qt import path is used (system installation, Debian package,
# where TuxonUI is found in a staging directory at build time).
set(TUXONUI_GALLERY_QML_IMPORT_DIR "${TuxonUI_QML_IMPORT_DIR}" CACHE STRING
    "QML import directory compiled into the Gallery (empty: default Qt import path)")
target_compile_definitions(tuxonui-gallery PRIVATE
    TUXONUI_GALLERY_VERSION="${PROJECT_VERSION}")
if(TUXONUI_GALLERY_QML_IMPORT_DIR)
    target_compile_definitions(tuxonui-gallery PRIVATE
        TUXONUI_GALLERY_QML_IMPORT_DIR="${TUXONUI_GALLERY_QML_IMPORT_DIR}")
endif()
# Not deployed with Qt: no qmlimportscanner scan for static plugins.
set_target_properties(tuxonui-gallery PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN TRUE)
install(TARGETS tuxonui-gallery RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES org.tuxonlabs.TuxonUIGallery.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)

# --- visual regression (M55.4) ------------------------------------------------
# Off by default: it needs Selawik, Noto, DejaVu and the Adwaita icon theme.
#   cmake -S gallery -B build-gallery ... -DTUXONUI_GALLERY_VISUAL_TEST=ON && ctest --test-dir build-gallery
option(TUXONUI_GALLERY_VISUAL_TEST "Register the visual regression test of the Gallery" OFF)
if(TUXONUI_GALLERY_VISUAL_TEST)
    enable_testing()
    qt_add_executable(gallery_visual_compare tests/visual_compare.cpp)
    target_link_libraries(gallery_visual_compare PRIVATE Qt6::Gui)
    set_target_properties(gallery_visual_compare PROPERTIES MACOSX_BUNDLE FALSE)
    execute_process(COMMAND fc-match -f "%{file}" Selawik OUTPUT_VARIABLE _selawik_file ERROR_QUIET)
    set(TUXONUI_GALLERY_SELAWIK_DIR "" CACHE PATH "Directory with Selawik (empty: auto)")
    if(NOT TUXONUI_GALLERY_SELAWIK_DIR AND _selawik_file MATCHES "[Ss]elaw")
        get_filename_component(TUXONUI_GALLERY_SELAWIK_DIR ${_selawik_file} DIRECTORY)
    endif()
    if(NOT TUXONUI_GALLERY_SELAWIK_DIR)
        message(FATAL_ERROR "TUXONUI_GALLERY_VISUAL_TEST needs Selawik (set TUXONUI_GALLERY_SELAWIK_DIR)")
    endif()
    add_test(NAME gallery_visual_regression
        COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/tests/run_visual_check.sh $<TARGET_FILE:tuxonui-gallery>
                $<TARGET_FILE:gallery_visual_compare> ${TUXONUI_GALLERY_SELAWIK_DIR}
                ${CMAKE_CURRENT_BINARY_DIR}/visual)
    set_tests_properties(gallery_visual_regression PROPERTIES TIMEOUT 600)
endif()

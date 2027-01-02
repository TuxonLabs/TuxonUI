# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT

# --- generated tokens (stage 1: validation, stage 2: C++ emitter) ---------------
set(TOKENS_TOOL ${PROJECT_SOURCE_DIR}/tools/tokens)
set(GEN_DIR ${CMAKE_CURRENT_BINARY_DIR}/gen)
set(GEN_HEADER ${GEN_DIR}/tuxonui_tokens_gen.h)
add_custom_command(OUTPUT ${GEN_HEADER}
    COMMAND Python3::Interpreter -I -B ${TOKENS_TOOL}/generate_tokens.py
            --colors ${TUXONUI_COLOR_TOKENS} --foundation ${TUXONUI_FOUNDATION_TOKENS}
            --emitter cpp --output ${GEN_HEADER}
    DEPENDS ${TOKENS_TOOL}/generate_tokens.py ${TOKENS_TOOL}/tuxon_tokens/__init__.py
            ${TOKENS_TOOL}/tuxon_tokens/model.py ${TOKENS_TOOL}/tuxon_tokens/emit_cpp.py
            ${TUXONUI_COLOR_TOKENS} ${TUXONUI_FOUNDATION_TOKENS}
    COMMENT "Generating TuxonUI tokens" VERBATIM)

configure_file(include/TuxonUI/version.h.in ${CMAKE_CURRENT_BINARY_DIR}/include/TuxonUI/version.h @ONLY)

set(PUBLIC_HEADERS
    include/TuxonUI/global.h
    include/TuxonUI/appearancesource.h
    include/TuxonUI/effectssource.h
    include/TuxonUI/runtime.h
    ${CMAKE_CURRENT_BINARY_DIR}/include/TuxonUI/version.h)

set(QML_OUT ${CMAKE_BINARY_DIR}/qml)

# Plugins in <qmldir>/Tuxon/UI must find libTuxonUI in <libdir> of a private prefix.
file(RELATIVE_PATH PLUGIN_TO_LIB /${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI /${CMAKE_INSTALL_LIBDIR})

qt_add_qml_module(TuxonUI
    URI Tuxon.UI
    VERSION 1.0
    SHARED
    OUTPUT_DIRECTORY ${QML_OUT}/Tuxon/UI
    PLUGIN_TARGET TuxonUIplugin
    SOURCES
        ${PUBLIC_HEADERS}
        ${GEN_HEADER}
        core/internal.h
        core/api.cpp
        core/resolver.h core/resolver.cpp
        core/portalsettingssource.h core/portalsettingssource.cpp
        core/stylehintssource.h core/stylehintssource.cpp
        core/effectsresolver.h core/effectsresolver.cpp
        core/fontselection.h core/fontselection.cpp
        core/themeruntime.h core/themeruntime.cpp
        qml/qmltheme.h qml/qmltheme.cpp
        qml/qmltypography.h qml/qmltypography.cpp
        qml/qmleffects.h qml/qmleffects.cpp
        qml/iconitem.h qml/iconitem.cpp
        qml/fallbackpalette.h qml/fallbackpalette.cpp
    QML_FILES
        qml/Surface.qml
        qml/FocusIndicator.qml
        qml/Separator.qml
    DEPENDENCIES QtQuick)

target_compile_definitions(TuxonUI PRIVATE TUXONUI_LIBRARY QT_NO_CAST_FROM_ASCII)
target_include_directories(TuxonUI
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
        $<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
    PRIVATE ${GEN_DIR} core qml)
target_link_libraries(TuxonUI
    PUBLIC Qt6::Core Qt6::Gui
    PRIVATE Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::DBus)
set_target_properties(TuxonUI PROPERTIES
    VERSION ${PROJECT_VERSION}
    SOVERSION 0
    CXX_VISIBILITY_PRESET hidden
    VISIBILITY_INLINES_HIDDEN ON)
# Report how many bindings qmlcachegen compiles to C++ (.aotstats next to the generated code).
set_target_properties(TuxonUI PROPERTIES QT_QMLCACHEGEN_ARGUMENTS "--verbose")
set_target_properties(TuxonUIplugin PROPERTIES
    INSTALL_RPATH "$ORIGIN/${PLUGIN_TO_LIB}")
target_include_directories(TuxonUIplugin PRIVATE ${GEN_DIR} core qml)

# --- Tuxon.UI.impl: private elements (not API, D07) ---------------------------
# Glyphs drawn from rectangles and text helpers, shared by the style and the
# components.
set(IMPL_QML
    impl/GlyphStroke.qml
    impl/Glyph.qml
    impl/StatusGlyph.qml)
foreach(f ${IMPL_QML})
    get_filename_component(n ${f} NAME)
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS ${n})
endforeach()
file(RELATIVE_PATH IMPL_PLUGIN_TO_LIB /${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/impl /${CMAKE_INSTALL_LIBDIR})
qt_add_qml_module(TuxonUIImpl
    URI Tuxon.UI.impl
    VERSION 1.0
    PLUGIN_TARGET TuxonUIImpl
    OUTPUT_DIRECTORY ${QML_OUT}/Tuxon/UI/impl
    QML_FILES ${IMPL_QML}
    SOURCES impl/mnemonictext.h impl/mnemonictext.cpp impl/modelentry.h impl/modelentry.cpp
    DEPENDENCIES QtQuick Tuxon.UI)
target_link_libraries(TuxonUIImpl PRIVATE Qt6::Quick TuxonUI)
target_include_directories(TuxonUIImpl PRIVATE ${GEN_DIR} core qml impl)
set_target_properties(TuxonUIImpl PROPERTIES
    INSTALL_RPATH "$ORIGIN/${IMPL_PLUGIN_TO_LIB}"
    QT_QMLCACHEGEN_ARGUMENTS "--verbose")

# --- Tuxon.UI.Style: Qt Quick Controls style ---------------------------------
# A QML plugin without its own backing library: the compiled QML of the
# style lives in the plugin (PACKAGING-AND-LICENSING: QML in library plugins).
set(STYLE_QML
    style/Label.qml
    style/Button.qml
    style/ToolButton.qml
    style/TextField.qml
    style/ScrollBar.qml
    style/ScrollView.qml
    style/ItemDelegate.qml
    style/ToolTip.qml
    style/Popup.qml
    style/CheckBox.qml
    style/Switch.qml
    style/Slider.qml
    style/ComboBox.qml
    style/Dialog.qml
    style/DialogButtonBox.qml
    style/Menu.qml
    style/MenuItem.qml
    style/MenuSeparator.qml
    style/ProgressBar.qml
    style/BusyIndicator.qml)
set(STYLE_INTERNAL_QML
    style/StyleMetrics.qml
    style/IconLabel.qml
    style/ButtonColors.qml
    style/ButtonBackground.qml)
set_source_files_properties(${STYLE_INTERNAL_QML} PROPERTIES QT_QML_INTERNAL_TYPE TRUE)
foreach(f ${STYLE_QML} ${STYLE_INTERNAL_QML})
    get_filename_component(n ${f} NAME)
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS ${n})
endforeach()

file(RELATIVE_PATH STYLE_PLUGIN_TO_LIB /${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Style /${CMAKE_INSTALL_LIBDIR})
qt_add_qml_module(TuxonUIStyle
    URI Tuxon.UI.Style
    VERSION 1.0
    PLUGIN_TARGET TuxonUIStyle
    OUTPUT_DIRECTORY ${QML_OUT}/Tuxon/UI/Style
    QML_FILES ${STYLE_QML} ${STYLE_INTERNAL_QML}
    # Controls the style does not implement fall back to Basic at run time.
    # Without a version: "auto" would take this module's 1.0 (M55.1, S-02).
    IMPORTS QtQuick.Controls.Basic
    DEPENDENCIES QtQuick QtQuick.Templates Tuxon.UI Tuxon.UI.impl)
target_link_libraries(TuxonUIStyle PRIVATE Qt6::Quick Qt6::QuickTemplates2 TuxonUI)
add_dependencies(TuxonUIStyle TuxonUIImpl)
target_include_directories(TuxonUIStyle PRIVATE ${GEN_DIR} core qml)
set_target_properties(TuxonUIStyle PROPERTIES
    INSTALL_RPATH "$ORIGIN/${STYLE_PLUGIN_TO_LIB}"
    QT_QMLCACHEGEN_ARGUMENTS "--verbose")

# --- Tuxon.UI.Components: composite components (D07) ---------------------------
# Built from the controls of Tuxon.UI.Style, imported directly: the components
# always have the Tuxon look and their bindings compile to C++ (D06, S-02).
set(COMPONENTS_QML
    components/ListHeaderColumn.qml
    components/ListHeader.qml
    components/Card.qml
    components/PageHeader.qml
    components/Section.qml
    components/NavigationItem.qml
    components/NavigationSidebar.qml
    components/SearchField.qml
    components/SegmentedControl.qml
    components/InfoBanner.qml
    components/EmptyState.qml
    components/ErrorState.qml
    components/LoadingState.qml
    components/StatusIndicator.qml)
foreach(f ${COMPONENTS_QML})
    get_filename_component(n ${f} NAME)
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS ${n})
endforeach()
file(RELATIVE_PATH COMPONENTS_PLUGIN_TO_LIB /${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Components /${CMAKE_INSTALL_LIBDIR})
qt_add_qml_module(TuxonUIComponents
    URI Tuxon.UI.Components
    VERSION 1.0
    PLUGIN_TARGET TuxonUIComponents
    OUTPUT_DIRECTORY ${QML_OUT}/Tuxon/UI/Components
    QML_FILES ${COMPONENTS_QML}
    DEPENDENCIES QtQuick QtQuick.Templates QtQuick.Layouts Tuxon.UI Tuxon.UI.impl Tuxon.UI.Style)
target_link_libraries(TuxonUIComponents PRIVATE Qt6::Quick Qt6::QuickTemplates2 TuxonUI)
target_include_directories(TuxonUIComponents PRIVATE ${GEN_DIR} core qml)
add_dependencies(TuxonUIComponents TuxonUIImpl TuxonUIStyle)
set_target_properties(TuxonUIComponents PROPERTIES
    INSTALL_RPATH "$ORIGIN/${COMPONENTS_PLUGIN_TO_LIB}"
    QT_QMLCACHEGEN_ARGUMENTS "--verbose")

# --- install ---------------------------------------------------------------
include(CMakePackageConfigHelpers)
install(TARGETS TuxonUI EXPORT TuxonUITargets
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(TARGETS TuxonUIplugin LIBRARY DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI)
install(FILES ${QML_OUT}/Tuxon/UI/qmldir ${QML_OUT}/Tuxon/UI/TuxonUI.qmltypes
    DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI)
# Sources of the compiled QML, as listed in qmldir, for qmllint and qmlls of
# consumers. At run time the compiled copies are used ("prefer" in qmldir).
install(FILES qml/Surface.qml qml/FocusIndicator.qml qml/Separator.qml
    DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/qml)
install(TARGETS TuxonUIStyle LIBRARY DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Style)
install(TARGETS TuxonUIImpl LIBRARY DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/impl)
install(TARGETS TuxonUIComponents LIBRARY DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Components)
install(FILES ${QML_OUT}/Tuxon/UI/Components/qmldir ${QML_OUT}/Tuxon/UI/Components/TuxonUIComponents.qmltypes
    DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Components)
install(FILES ${COMPONENTS_QML} DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Components)
install(FILES ${QML_OUT}/Tuxon/UI/impl/qmldir ${QML_OUT}/Tuxon/UI/impl/TuxonUIImpl.qmltypes
    DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/impl)
install(FILES ${IMPL_QML} DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/impl)
install(FILES ${QML_OUT}/Tuxon/UI/Style/qmldir ${QML_OUT}/Tuxon/UI/Style/TuxonUIStyle.qmltypes
    DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Style)
install(FILES ${STYLE_QML} ${STYLE_INTERNAL_QML} DESTINATION ${TUXONUI_QML_INSTALL_DIR}/Tuxon/UI/Style)
install(FILES ${PUBLIC_HEADERS} DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/TuxonUI)
install(FILES ${TUXONUI_COLOR_TOKENS} ${TUXONUI_FOUNDATION_TOKENS}
    DESTINATION ${CMAKE_INSTALL_DATADIR}/tuxonui/tokens)

set(CONFIG_DIR ${CMAKE_INSTALL_LIBDIR}/cmake/TuxonUI)
install(EXPORT TuxonUITargets NAMESPACE TuxonUI:: DESTINATION ${CONFIG_DIR})
configure_package_config_file(${PROJECT_SOURCE_DIR}/cmake/TuxonUIConfig.cmake.in
    ${CMAKE_CURRENT_BINARY_DIR}/TuxonUIConfig.cmake INSTALL_DESTINATION ${CONFIG_DIR}
    PATH_VARS TUXONUI_QML_INSTALL_DIR)
# 0.x: only the same minor version is compatible (ARCHITECTURE §5.3).
write_basic_package_version_file(${CMAKE_CURRENT_BINARY_DIR}/TuxonUIConfigVersion.cmake
    COMPATIBILITY SameMinorVersion)
install(FILES ${CMAKE_CURRENT_BINARY_DIR}/TuxonUIConfig.cmake ${CMAKE_CURRENT_BINARY_DIR}/TuxonUIConfigVersion.cmake
    DESTINATION ${CONFIG_DIR})

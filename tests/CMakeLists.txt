# SPDX-FileCopyrightText: 2026 Michał Mazur (TuxonLabs)
#
# SPDX-License-Identifier: MIT
find_package(Qt6 6.8 REQUIRED COMPONENTS Test QuickTest)

set(SUPPORT ${CMAKE_CURRENT_SOURCE_DIR}/support)
set(RUN_PRIVATE ${SUPPORT}/run-private.sh ${SUPPORT}/private-bus.conf)

# --- private font environments ------------------------------------------------
# Selawik is not packaged in Debian; its directory is found once at configure time.
execute_process(COMMAND fc-match -f "%{file}" Selawik OUTPUT_VARIABLE _selawik_file ERROR_QUIET)
set(TUXONUI_TEST_SELAWIK_DIR "" CACHE PATH "Directory with Selawik for the font tests (empty: auto)")
if(NOT TUXONUI_TEST_SELAWIK_DIR AND _selawik_file MATCHES "[Ss]elaw")
    get_filename_component(TUXONUI_TEST_SELAWIK_DIR ${_selawik_file} DIRECTORY)
endif()
set(NOTO_DIR /usr/share/fonts/truetype/noto)
set(DEJAVU_DIR /usr/share/fonts/truetype/dejavu)
function(font_conf name)
    set(FONT_SET ${name})
    set(FONT_DIRS "")
    foreach(d IN LISTS ARGN)
        string(APPEND FONT_DIRS "  <dir>${d}</dir>\n")
    endforeach()
    set(FONT_CACHE ${CMAKE_CURRENT_BINARY_DIR}/fontcache-${name})
    configure_file(${SUPPORT}/fonts.conf.in ${CMAKE_CURRENT_BINARY_DIR}/fonts-${name}.conf @ONLY)
endfunction()
font_conf(fallback ${NOTO_DIR} ${DEJAVU_DIR})
font_conf(system ${DEJAVU_DIR})
if(TUXONUI_TEST_SELAWIK_DIR)
    font_conf(primary ${TUXONUI_TEST_SELAWIK_DIR} ${NOTO_DIR} ${DEJAVU_DIR})
    set(DEFAULT_FONTS primary)
else()
    message(WARNING "Selawik not found: the primary-font tests are not registered")
    set(DEFAULT_FONTS fallback)
endif()

set(TEST_ENV
    QML_IMPORT_PATH=${CMAKE_BINARY_DIR}/qml
    QT_QPA_PLATFORM=offscreen
    QT_QUICK_BACKEND=software
    LC_ALL=C.UTF-8)

function(tuxonui_test name)
    cmake_parse_arguments(T "" "FONTS" "ENV;COMMAND" ${ARGN})
    if(NOT T_FONTS)
        set(T_FONTS ${DEFAULT_FONTS})
    endif()
    add_test(NAME ${name} COMMAND ${RUN_PRIVATE} ${T_COMMAND})
    set_tests_properties(${name} PROPERTIES
        ENVIRONMENT "${TEST_ENV};FONTCONFIG_FILE=${CMAKE_CURRENT_BINARY_DIR}/fonts-${T_FONTS}.conf;${T_ENV}"
        TIMEOUT 120)
endfunction()

function(internal_test target)
    add_executable(${target} ${ARGN})
    target_include_directories(${target} PRIVATE
        ${PROJECT_SOURCE_DIR}/src/core ${PROJECT_SOURCE_DIR}/src/qml ${CMAKE_BINARY_DIR}/src/gen)
    target_link_libraries(${target} PRIVATE TuxonUI Qt6::Test Qt6::Qml Qt6::Quick Qt6::DBus)
    add_dependencies(${target} TuxonUIplugin)
endfunction()

add_executable(fake_portal support/fake_portal.cpp)
target_link_libraries(fake_portal PRIVATE Qt6::DBus)

internal_test(tst_appearance auto/tst_appearance.cpp auto/fakeportal.h)
target_compile_definitions(tst_appearance PRIVATE FAKE_PORTAL="$<TARGET_FILE:fake_portal>")
add_dependencies(tst_appearance fake_portal)
tuxonui_test(tst_appearance COMMAND $<TARGET_FILE:tst_appearance>)

internal_test(tst_tokens auto/tst_tokens.cpp)
target_compile_definitions(tst_tokens PRIVATE COLOR_TOKENS="${TUXONUI_COLOR_TOKENS}"
                                              FOUNDATION_TOKENS="${TUXONUI_FOUNDATION_TOKENS}")
tuxonui_test(tst_tokens COMMAND $<TARGET_FILE:tst_tokens>)

internal_test(tst_runtime auto/tst_runtime.cpp)
foreach(fonts IN ITEMS primary fallback system)
    if(fonts STREQUAL "primary" AND NOT TUXONUI_TEST_SELAWIK_DIR)
        continue()
    endif()
    tuxonui_test(tst_runtime_fonts_${fonts} FONTS ${fonts} ENV TUXONUI_EXPECT_FAMILY=${fonts}
                 COMMAND $<TARGET_FILE:tst_runtime>)
endforeach()
tuxonui_test(tst_runtime_hidpi ENV QT_SCALE_FACTOR=2 TUXONUI_EXPECT_DPR=2
             COMMAND $<TARGET_FILE:tst_runtime> typography_hidpiNotDoubled typography_rolesFromTokens)

add_executable(tst_qml_foundation qml/main.cpp)
target_link_libraries(tst_qml_foundation PRIVATE Qt6::QuickTest Qt6::Gui)
add_dependencies(tst_qml_foundation TuxonUIplugin)
tuxonui_test(tst_qml_foundation COMMAND $<TARGET_FILE:tst_qml_foundation> -input ${CMAKE_CURRENT_SOURCE_DIR}/qml)

# --- static checks -------------------------------------------------------------
add_test(NAME tokens_generator_unittests
    COMMAND Python3::Interpreter -I -B -m unittest discover -s ${PROJECT_SOURCE_DIR}/tools/tokens/tests)
add_test(NAME foundation_validator
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/docs/design-language/foundation/tools/validate_foundation_tokens.py)
add_test(NAME foundation_validator_unittests
    COMMAND Python3::Interpreter -I -B -m unittest discover -s ${PROJECT_SOURCE_DIR}/docs/design-language/foundation/tools)
add_test(NAME color_validator
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/docs/design-language/color/tools/validate_color_tokens.py)
add_test(NAME color_validator_unittests
    COMMAND Python3::Interpreter -I -B -m unittest discover -s ${PROJECT_SOURCE_DIR}/docs/design-language/color/tools)
add_test(NAME color_literals
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/tools/check_color_literals.py ${PROJECT_SOURCE_DIR})
add_test(NAME qmllint_module COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target TuxonUI_qmllint)
set_tests_properties(qmllint_module PROPERTIES FAIL_REGULAR_EXPRESSION "Warning|Error|warning|error")
add_test(NAME qml_aot_compilation
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/tools/check_aot.py ${CMAKE_BINARY_DIR}/src/.rcc)
add_test(NAME qmllint_tests
    COMMAND $<TARGET_FILE:Qt6::qmllint> -I ${CMAKE_BINARY_DIR}/qml ${CMAKE_CURRENT_SOURCE_DIR}/qml/tst_foundation.qml)
set_tests_properties(qmllint_tests PROPERTIES FAIL_REGULAR_EXPRESSION "Warning|Error")
# --- Tuxon.UI.Style (M55.3) ---------------------------------------------------
add_executable(tst_style style/main.cpp)
target_link_libraries(tst_style PRIVATE TuxonUI Qt6::QuickTest Qt6::Gui)
add_dependencies(tst_style TuxonUIplugin TuxonUIStyle TuxonUIImpl TuxonUIComponents)
tuxonui_test(tst_style COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_style.qml)
set_tests_properties(tst_style PROPERTIES TIMEOUT 300)
# Hover contract (M55.3A): the pointer stays over controls for 10 s.
tuxonui_test(tst_style_hover COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_hover.qml)
set_tests_properties(tst_style_hover PROPERTIES TIMEOUT 300)
# State matrix: Button, ToolButton, ItemDelegate on surface.base and in a side
# navigation, Light and Dark; distinct states and indicator contrast.
tuxonui_test(tst_style_states COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_state_matrix.qml)
set_tests_properties(tst_style_states PROPERTIES TIMEOUT 120)
tuxonui_test(tst_style_p1 COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_controls.qml)
tuxonui_test(tst_style_p1_overlays COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_overlays.qml)
tuxonui_test(tst_style_p1_progress COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_progress.qml)
tuxonui_test(tst_components COMMAND $<TARGET_FILE:tst_style> -input ${CMAKE_CURRENT_SOURCE_DIR}/components/tst_components.qml)
add_executable(tst_style_accessible style/tst_style_accessible.cpp)
target_link_libraries(tst_style_accessible PRIVATE TuxonUI Qt6::Test Qt6::Qml Qt6::Quick)
add_dependencies(tst_style_accessible TuxonUIplugin TuxonUIStyle TuxonUIImpl TuxonUIComponents)
tuxonui_test(tst_style_accessible COMMAND $<TARGET_FILE:tst_style_accessible>)
# InfoBanner announcements and NavigationSidebar activation by assistive technology (M55.5A).
add_executable(tst_components_accessible components/tst_components_accessible.cpp)
target_link_libraries(tst_components_accessible PRIVATE TuxonUI Qt6::Test Qt6::Qml Qt6::Quick)
add_dependencies(tst_components_accessible TuxonUIplugin TuxonUIStyle TuxonUIImpl TuxonUIComponents)
tuxonui_test(tst_components_accessible COMMAND $<TARGET_FILE:tst_components_accessible>)
add_test(NAME qmllint_style COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target TuxonUIStyle_qmllint)
set_tests_properties(qmllint_style PROPERTIES FAIL_REGULAR_EXPRESSION "Warning|Error|warning|error")
add_test(NAME qmllint_style_tests
    COMMAND $<TARGET_FILE:Qt6::qmllint> -I ${CMAKE_BINARY_DIR}/qml ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_style.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_hover.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_state_matrix.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_controls.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_overlays.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/style/tst_p1_progress.qml
            ${CMAKE_CURRENT_SOURCE_DIR}/components/tst_components.qml)
set_tests_properties(qmllint_style_tests PROPERTIES FAIL_REGULAR_EXPRESSION "Warning|Error")
# No file of the style may be a copy of a Qt style (ARCHITECTURE §6).
add_test(NAME style_not_copied
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/tools/check_style_not_copied.py
            ${PROJECT_SOURCE_DIR}/src/style ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_QML}/QtQuick/Controls)

# The literal check must reject a file with literals (guards against a check that finds nothing).
add_test(NAME color_literals_detects_violations
    COMMAND Python3::Interpreter -I -B ${PROJECT_SOURCE_DIR}/tools/check_color_literals.py
            ${CMAKE_CURRENT_SOURCE_DIR}/support/literal-fixture src)
set_tests_properties(color_literals_detects_violations PROPERTIES WILL_FAIL TRUE)

cmake_minimum_required(VERSION 3.21)
project(QmlTuiImage VERSION 0.6.0 LANGUAGES CXX)

if(NOT CMAKE_CXX_STANDARD)
    set(CMAKE_CXX_STANDARD 17)
endif()
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    set(_image_is_top_level ON)
else()
    set(_image_is_top_level OFF)
endif()

set(_image_default_tests ${_image_is_top_level})
if(EMSCRIPTEN)
    set(_image_default_tests OFF)
endif()

option(QMLTUI_IMAGE_BUILD_TESTS "Build QmlTui.Image unit and scenario tests" ${_image_default_tests})
option(QMLTUI_IMAGE_BUILD_EXAMPLES "Build QmlTui.Image example apps" ${_image_is_top_level})
option(QMLTUI_IMAGE_INSTALL "Generate install rules for QmlTui.Image" ${_image_is_top_level})
option(QMLTUI_USE_INSTALLED "Consume an installed QmlTui 0.6 package instead of FetchContent" OFF)

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

set(QMLTUI_INSTALL_QMLDIR "${CMAKE_INSTALL_LIBDIR}/qml" CACHE STRING
    "Install location for QmlTui QML modules")
set(QMLTUI_IMAGE_INSTALL_DOCDIR "${CMAKE_INSTALL_DATADIR}/doc/QmlTuiImage" CACHE STRING
    "Install location for QmlTui.Image documentation and license notices")

if(_image_is_top_level)
    if(QMLTUI_IMAGE_BUILD_TESTS)
        include(CTest)
    endif()
    if(NOT TARGET QmlTui::Core)
        if(QMLTUI_USE_INSTALLED)
            find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml Gui Network)
            qt_standard_project_setup(REQUIRES 6.8)
            if(QMLTUI_IMAGE_BUILD_EXAMPLES)
                find_package(QmlTui 0.6 REQUIRED COMPONENTS Core Controls OPTIONAL_COMPONENTS Runner)
            else()
                find_package(QmlTui 0.6 REQUIRED COMPONENTS Core OPTIONAL_COMPONENTS Controls Runner)
            endif()
        else()
            include(FetchContent)
            set(QMLTUI_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
            set(QMLTUI_BUILD_TESTS OFF CACHE BOOL "" FORCE)
            set(QMLTUI_BUILD_BENCHMARKS OFF CACHE BOOL "" FORCE)
            set(_default_qmltui_dir "${PROJECT_SOURCE_DIR}/../qmltui")
            if(NOT FETCHCONTENT_SOURCE_DIR_QMLTUI AND EXISTS "${_default_qmltui_dir}/CMakeLists.txt")
                FetchContent_Declare(
                    qmltui
                    SOURCE_DIR "${_default_qmltui_dir}"
                )
            else()
                FetchContent_Declare(
                    qmltui
                    GIT_REPOSITORY https://github.com/qmltui/qmltui.git
                    GIT_TAG main
                    GIT_SHALLOW TRUE
                )
            endif()
            FetchContent_MakeAvailable(qmltui)
            find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml Gui Network)
            qt_standard_project_setup(REQUIRES 6.8)
        endif()
    else()
        find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml Gui Network)
    endif()
    if(QMLTUI_IMAGE_BUILD_TESTS)
        find_package(Qt6 6.8 REQUIRED COMPONENTS Test)
    endif()
    set(QMLTUI_RECORD_DIR "${PROJECT_SOURCE_DIR}/docs/assets/casts")
    file(MAKE_DIRECTORY "${QMLTUI_RECORD_DIR}")
    find_program(QMLTUI_AGG_EXECUTABLE NAMES agg HINTS "$ENV{HOME}/.cargo/bin")
    if(QMLTUI_AGG_EXECUTABLE)
        set(QMLTUI_RECORD_POST_COMMAND
            "${QMLTUI_AGG_EXECUTABLE}"
            --theme asciinema
            --text-font-family "JetBrains Mono,Fira Code,SF Mono,Menlo,Consolas,Adwaita Mono,JetBrainsMono Nerd Font,Noto Sans Symbols 2,DejaVu Sans Mono,Liberation Mono"
            --quiet
            "<CAST>"
            "<CAST_STEM>.gif"
        )
    endif()
else()
    find_package(Qt6 6.8 REQUIRED COMPONENTS Core Qml Gui Network)
endif()

if(NOT QT_QML_OUTPUT_DIRECTORY)
    set(QT_QML_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/qml" CACHE PATH
        "Build-tree location for generated QML modules")
endif()

if(NOT QT6_IS_SHARED_LIBS_BUILD OR (DEFINED BUILD_SHARED_LIBS AND NOT BUILD_SHARED_LIBS))
    set(_image_static_qml_module STATIC)
else()
    set(_image_static_qml_module)
endif()

set(_image_rpath_origin "")
if(APPLE)
    set(_image_rpath_origin "@loader_path")
elseif(UNIX AND NOT EMSCRIPTEN)
    set(_image_rpath_origin "$ORIGIN")
endif()

function(_qmltui_image_set_install_rpath target install_dir)
    if(NOT _image_rpath_origin OR CMAKE_SKIP_INSTALL_RPATH OR CMAKE_SKIP_RPATH)
        return()
    endif()
    if(IS_ABSOLUTE "${install_dir}")
        set(_full_install_dir "${install_dir}")
    else()
        set(_full_install_dir "${CMAKE_INSTALL_PREFIX}/${install_dir}")
    endif()
    set(_full_libdir "${CMAKE_INSTALL_FULL_LIBDIR}")
    cmake_path(NORMAL_PATH _full_install_dir)
    cmake_path(NORMAL_PATH _full_libdir)
    file(RELATIVE_PATH _rel_libdir "${_full_install_dir}" "${_full_libdir}")
    if(_rel_libdir STREQUAL "" OR _rel_libdir STREQUAL ".")
        set(_rpath "${_image_rpath_origin}")
    else()
        string(REGEX REPLACE "/+$" "" _rel_libdir "${_rel_libdir}")
        set(_rpath "${_image_rpath_origin};${_image_rpath_origin}/${_rel_libdir}")
    endif()
    set_target_properties(${target} PROPERTIES INSTALL_RPATH "${_rpath}")
endfunction()

set(_image_module_deps
    DEPENDENCIES
        QtQml
)
get_target_property(_qmltui_is_imported QmlTui::Core IMPORTED)
if(_qmltui_is_imported)
    list(APPEND _image_module_deps QmlTui)
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _image_module_deps IMPORT_PATH "${QmlTui_QML_IMPORT_PATH}")
    endif()
else()
    list(APPEND _image_module_deps TARGET QmlTui::Core)
endif()

set(_image_public_headers
    src/QmlTui/Image/ImageExport.h
    src/QmlTui/Image/Image.h
    src/QmlTui/Image/AnimatedSprite.h
    src/QmlTui/Image/ImageProvider.h
    src/QmlTui/Image/TerminalGraphics.h
)

qt_add_qml_module(QmlTuiImage
    URI QmlTui.Image
    ${_image_static_qml_module}
    OUTPUT_TARGETS _image_output_targets
    OUTPUT_DIRECTORY "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/Image"
    SOURCES
        ${_image_public_headers}
        src/QmlTui/Image/Image.cpp
        src/QmlTui/Image/AnimatedSprite.cpp
        src/QmlTui/Image/ImageProvider.cpp
        src/QmlTui/Image/TerminalGraphics.cpp
    ${_image_module_deps}
)

target_include_directories(QmlTuiImage
    PUBLIC
        $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/src/QmlTui/Image
)

target_link_libraries(QmlTuiImage
    PUBLIC
        Qt6::Core
        Qt6::Qml
        Qt6::Gui
        QmlTui::Core
    PRIVATE
        Qt6::Network
)

set(_image_is_static FALSE)
get_target_property(_image_library_type QmlTuiImage TYPE)
if(_image_library_type STREQUAL "STATIC_LIBRARY")
    set(_image_is_static TRUE)
    target_compile_definitions(QmlTuiImage PUBLIC QMLTUI_IMAGE_STATIC)
    target_link_libraries(QmlTuiImage INTERFACE QmlTuiImageplugin)
else()
    target_compile_definitions(QmlTuiImage PRIVATE QMLTUI_IMAGE_LIBRARY)
    if(_image_library_type STREQUAL "SHARED_LIBRARY")
        if(PROJECT_VERSION_MAJOR EQUAL 0)
            set(_image_soversion "${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}")
        else()
            set(_image_soversion "${PROJECT_VERSION_MAJOR}")
        endif()
        set_target_properties(QmlTuiImage PROPERTIES
            VERSION "${PROJECT_VERSION}"
            SOVERSION "${_image_soversion}"
        )
        unset(_image_soversion)
    endif()
endif()

set_target_properties(QmlTuiImage PROPERTIES EXPORT_NAME Image)
set_target_properties(QmlTuiImageplugin PROPERTIES EXPORT_NAME ImagePlugin)
_qmltui_image_set_install_rpath(QmlTuiImage "${CMAKE_INSTALL_LIBDIR}")
_qmltui_image_set_install_rpath(QmlTuiImageplugin "${QMLTUI_INSTALL_QMLDIR}/QmlTui/Image")

if(NOT TARGET QmlTui::Image)
    add_library(QmlTui::Image ALIAS QmlTuiImage)
endif()
if(NOT TARGET QmlTui::ImagePlugin)
    add_library(QmlTui::ImagePlugin ALIAS QmlTuiImageplugin)
endif()

set(QmlTuiImage_QML_IMPORT_PATH "${QT_QML_OUTPUT_DIRECTORY}")
set(QmlTuiImage_DOC_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
set(QmlTuiImage_LICENSE_FILES
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSE.md"
    "${CMAKE_CURRENT_SOURCE_DIR}/LICENSES/BSD-3-Clause.txt"
)
if(NOT _image_is_top_level)
    set(QmlTuiImage_QML_IMPORT_PATH "${QmlTuiImage_QML_IMPORT_PATH}" PARENT_SCOPE)
    set(QmlTuiImage_DOC_DIR "${QmlTuiImage_DOC_DIR}" PARENT_SCOPE)
    set(QmlTuiImage_LICENSE_FILES "${QmlTuiImage_LICENSE_FILES}" PARENT_SCOPE)
endif()

if(QMLTUI_IMAGE_INSTALL AND (_qmltui_is_imported OR QMLTUI_INSTALL))
    install(TARGETS QmlTuiImage
        EXPORT QmlTuiImageTargets
        LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
    )
    install(TARGETS QmlTuiImageplugin
        EXPORT QmlTuiImageTargets
        LIBRARY DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/Image"
        RUNTIME DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/Image"
        ARCHIVE DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/Image"
    )
    if(_image_output_targets)
        install(TARGETS ${_image_output_targets}
            EXPORT QmlTuiImageTargets
            LIBRARY DESTINATION "${CMAKE_INSTALL_LIBDIR}"
            ARCHIVE DESTINATION "${CMAKE_INSTALL_LIBDIR}"
            OBJECTS DESTINATION "${CMAKE_INSTALL_LIBDIR}"
        )
    endif()
    install(FILES
        "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/Image/qmldir"
        "${QT_QML_OUTPUT_DIRECTORY}/QmlTui/Image/QmlTuiImage.qmltypes"
        DESTINATION "${QMLTUI_INSTALL_QMLDIR}/QmlTui/Image"
    )
    install(FILES ${_image_public_headers}
        DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/QmlTui/Image"
    )

    configure_package_config_file(
        cmake/QmlTuiImageConfig.cmake.in
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiImageConfig.cmake"
        INSTALL_DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiImage"
        PATH_VARS QMLTUI_INSTALL_QMLDIR QMLTUI_IMAGE_INSTALL_DOCDIR
    )
    if(PROJECT_VERSION_MAJOR EQUAL 0)
        set(_image_version_compat SameMinorVersion)
    else()
        set(_image_version_compat SameMajorVersion)
    endif()
    write_basic_package_version_file(
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiImageConfigVersion.cmake"
        VERSION "${PROJECT_VERSION}"
        COMPATIBILITY ${_image_version_compat}
    )
    unset(_image_version_compat)
    install(EXPORT QmlTuiImageTargets
        FILE QmlTuiImageTargets.cmake
        NAMESPACE QmlTui::
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiImage"
    )
    install(FILES
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiImageConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/QmlTuiImageConfigVersion.cmake"
        DESTINATION "${CMAKE_INSTALL_LIBDIR}/cmake/QmlTuiImage"
    )
    install(FILES
        LICENSE.md
        LICENSES/BSD-3-Clause.txt
        DESTINATION "${QMLTUI_IMAGE_INSTALL_DOCDIR}"
    )
endif()

if(QMLTUI_IMAGE_BUILD_TESTS)
    set(_image_test_import_dirs "${QT_QML_OUTPUT_DIRECTORY}")
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _image_test_import_dirs "${QmlTui_QML_IMPORT_PATH}")
    endif()
    list(REMOVE_DUPLICATES _image_test_import_dirs)
    if(WIN32)
        string(REPLACE ";" "\\;" _image_test_import_path "${_image_test_import_dirs}")
    else()
        string(JOIN ":" _image_test_import_path ${_image_test_import_dirs})
    endif()

    function(_qmltui_image_add_unit_test name source)
        qt_add_executable(${name} ${source})
        target_link_libraries(${name} PRIVATE
            Qt6::Core
            Qt6::Gui
            Qt6::Qml
            Qt6::Test
            QmlTui::Core
            QmlTui::Image
            ${ARGN}
        )
        if(TARGET QmlTuiImageplugin)
            add_dependencies(${name} QmlTuiImageplugin)
        endif()
        add_test(NAME ${name} COMMAND ${name})
        set_tests_properties(${name} PROPERTIES
            ENVIRONMENT "QML2_IMPORT_PATH=${_image_test_import_path};QML_IMPORT_PATH=${_image_test_import_path}"
            LABELS "Unit"
        )
    endfunction()

    _qmltui_image_add_unit_test(test_image tests/test_image.cpp Qt6::Network)
    _qmltui_image_add_unit_test(test_animated_sprite tests/test_animated_sprite.cpp)
    if(TARGET QmlTui::Runner)
        _qmltui_image_add_unit_test(test_kitty_graphics tests/test_kitty_graphics.cpp QmlTui::Runner)
    endif()
endif()

if(QMLTUI_IMAGE_BUILD_EXAMPLES)
    add_subdirectory(examples/hello_image)
    if(TARGET QmlTui::Controls)
        add_subdirectory(examples/live_image)
    else()
        message(STATUS "QmlTui.Image: skipping examples/live_image (QmlTui::Controls not found)")
    endif()
endif()

if(_image_is_top_level AND COMMAND qmltui_scenario_editor_support)
    qmltui_scenario_editor_support()
endif()

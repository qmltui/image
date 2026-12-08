# Dynamic pictures from C++: an image:// URL served asynchronously by a
# qmltui::AsyncImageProvider. The executable owns the QML module so it runs
# from a shell without an import-path environment variable.
set(live_image_sources frameprovider.h frameprovider.cpp)

set(_live_image_deps
    DEPENDENCIES
        TARGET QmlTuiImage
)
get_target_property(_core_imported QmlTui::Core IMPORTED)
if(_core_imported)
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _live_image_deps IMPORT_PATH "${QmlTui_QML_IMPORT_PATH}")
    endif()
else()
    list(APPEND _live_image_deps
        TARGET QmlTui::Core
        TARGET QmlTui::Controls
    )
endif()

qt_add_executable(qmltui_live_image_demo main.cpp)
qt_add_qml_module(qmltui_live_image_demo
    URI LiveImageDemo
    SOURCES ${live_image_sources}
    QML_FILES Main.qml
    ${_live_image_deps}
)
target_link_libraries(qmltui_live_image_demo PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    QmlTui::Core
    QmlTui::Controls
    QmlTui::Image
)
if(TARGET QmlTuiImageplugin)
    add_dependencies(qmltui_live_image_demo QmlTuiImageplugin)
endif()

if(QMLTUI_IMAGE_INSTALL AND NOT EMSCRIPTEN)
    _qmltui_image_set_install_rpath(qmltui_live_image_demo "${CMAKE_INSTALL_BINDIR}")
    install(TARGETS qmltui_live_image_demo
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        COMPONENT examples
    )
endif()

if(COMMAND qmltui_wasm_app)
    qmltui_wasm_app(qmltui_live_image_demo)
endif()

if(BUILD_TESTING AND TARGET QmlTui::Runner)
    target_link_libraries(qmltui_live_image_demo PRIVATE QmlTui::Runner)
    qmltui_add_scenario(
        NAME live_image_smoke
        TARGET qmltui_live_image_demo
        SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/test_live_image.js"
        COLUMNS 80
        ROWS 24
    )
    qmltui_add_scenario(
        NAME live_image_large
        TARGET qmltui_live_image_demo
        SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/test_live_image.js"
        COLUMNS 240
        ROWS 72
    )
    if(QMLTUI_RECORD_DIR)
        qmltui_add_scenario(
            NAME live_image_demo
            TARGET qmltui_live_image_demo
            SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/demo.js"
            COLUMNS 96
            ROWS 24
            CLOCK REAL
            RECORD live_image.cast
            LABELS Demo
        )
    endif()
endif()

if(QMLTUI_IMAGE_BUILD_TESTS)
    qt_add_executable(test_live_image_provider test_frameprovider.cpp frameprovider.cpp frameprovider.h)
    target_link_libraries(test_live_image_provider PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Test QmlTui::Image)
    add_test(NAME live_image_provider COMMAND test_live_image_provider)
    set_tests_properties(live_image_provider PROPERTIES LABELS "Unit")
endif()

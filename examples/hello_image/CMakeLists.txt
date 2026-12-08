if(TARGET QmlTui::Core)
    set(_ex_core QmlTui::Core)
else()
    set(_ex_core qmltui::core)
endif()

if(TARGET QmlTui::Runner)
    set(_ex_runner QmlTui::Runner)
elseif(TARGET qmltui::runner)
    set(_ex_runner qmltui::runner)
else()
    set(_ex_runner "")
endif()

set(_hello_deps
    DEPENDENCIES
        TARGET QmlTuiImage
)
get_target_property(_core_imported ${_ex_core} IMPORTED)
if(_core_imported)
    if(QmlTui_QML_IMPORT_PATH)
        list(APPEND _hello_deps IMPORT_PATH "${QmlTui_QML_IMPORT_PATH}")
    endif()
else()
    list(APPEND _hello_deps
        TARGET ${_ex_core}
    )
endif()

qt_add_executable(image_hello
    main.cpp
)

qt_add_qml_module(image_hello
    URI ImageHelloExample
    QML_FILES
        Main.qml
    ${_hello_deps}
)

qt_add_resources(image_hello "image_hello_assets"
    PREFIX "/hello_image/assets"
    BASE "${PROJECT_SOURCE_DIR}/docs/assets"
    FILES
        "${PROJECT_SOURCE_DIR}/docs/assets/bike-picsum.jpg"
        "${PROJECT_SOURCE_DIR}/docs/assets/panda.png"
        "${PROJECT_SOURCE_DIR}/docs/assets/loading.png"
)

target_link_libraries(image_hello PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    ${_ex_core}
    QmlTui::Image
)
if(TARGET QmlTuiImageplugin)
    add_dependencies(image_hello QmlTuiImageplugin)
endif()

if(QMLTUI_IMAGE_INSTALL AND NOT EMSCRIPTEN)
    _qmltui_image_set_install_rpath(image_hello "${CMAKE_INSTALL_BINDIR}")
    install(TARGETS image_hello
        RUNTIME DESTINATION "${CMAKE_INSTALL_BINDIR}"
        COMPONENT examples
    )
endif()

if(QMLTUI_IMAGE_BUILD_TESTS AND _ex_runner)
    target_link_libraries(image_hello PRIVATE ${_ex_runner})
    qmltui_add_scenario(
        NAME test_runner_image_hello
        TARGET image_hello
        SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/smoke.js"
        COLUMNS 90
        ROWS 24
        CLOCK VIRTUAL
    )
    if(QMLTUI_RECORD_DIR)
        qmltui_add_scenario(
            NAME image_hello_demo
            TARGET image_hello
            SCRIPT "${CMAKE_CURRENT_SOURCE_DIR}/demo.js"
            COLUMNS 90
            ROWS 24
            CLOCK VIRTUAL
            RECORD hello_image.cast
            LABELS Demo
        )
    endif()
endif()

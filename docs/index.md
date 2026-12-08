# `QmlTui.Image`

Official raster image and sprite-sheet rendering add-on for [QmlTui](https://github.com/qmltui/qmltui).

`QmlTui.Image` brings [`Image`](image.md), [`AnimatedSprite`](animatedsprite.md), and [`qmltui::ImageProvider` / `qmltui::AsyncImageProvider`](imageprovider.md) to QmlTui applications, rendering local files, `qrc:` resources, `http(s):` URLs, and in-memory `QImage` frames via **Kitty graphics**, **Sixel**, **Unicode HalfBlock**, **Braille**, or **ASCII** fallback—while keeping core `QmlTui` completely free of `Qt6::Gui`.

![QmlTui.Image Example](assets/casts/hello_image.gif)

For full-featured showcases using `QmlTui.Image`, see [`file_manager`](https://github.com/qmltui/apps/tree/main/apps/file_manager) and [`qtape`](https://github.com/qmltui/apps/tree/main/apps/qtape) in [`qmltui/apps`](https://github.com/qmltui/apps).

## Documentation

- **[`Image` QML Type](image.md)**: Sources (`file:`, `qrc:`, `http(s):`, `image://`, `QImage`), render modes (`Auto`, `Kitty`, `Sixel`, `HalfBlock`, `Braille`, `ASCII`), fill modes, alpha compositing, and sprite-sheet clipping.
- **[`AnimatedSprite` QML Type](animatedsprite.md)**: Frame-grid sprite-sheet playback driven by `qmltui::ClockTimer` (deterministic under `Runner` virtual time).
- **[`ImageProvider` & `AsyncImageProvider` (C++)](imageprovider.md)**: Custom `image://<id>/...` providers serving synchronous or worker-thread `QImage` frames.

## Requirements

- CMake 3.21+, C++17
- Qt 6.8+ (`Core`, `Qml`, `Gui`, `Network`; `Test` for unit tests)
- [QmlTui](https://github.com/qmltui/qmltui) 0.6+

## Quick Example

```qml
pragma ComponentBehavior: Bound

import QtQml
import QmlTui
import QmlTui.Image

Terminal {
    id: root

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Q || event.key === Qt.Key_Escape) {
            Qt.quit();
            event.accepted = true;
        }
    }

    Image {
        anchors.fill: parent
        source: "qrc:/assets/cover.png"
        fillMode: Image.PreserveAspectFit
        renderMode: Image.Auto
    }
}
```

See [`examples/hello_image/`](../examples/hello_image/) (`./build/examples/hello_image/image_hello`) for an interactive `Image` + `AnimatedSprite` example, and [`examples/live_image/`](../examples/live_image/) (`./build/examples/live_image/qmltui_live_image_demo`) for streaming frames from a C++ `AsyncImageProvider`.

## Consuming in CMake

### Option 1: CMake `FetchContent`

```cmake
include(FetchContent)
FetchContent_Declare(
    qmltui_image
    GIT_REPOSITORY https://github.com/qmltui/image.git
    GIT_TAG main
    GIT_SHALLOW TRUE
)
FetchContent_MakeAvailable(qmltui_image)

qt_add_qml_module(my_app
    URI MyApp
    QML_FILES Main.qml
    DEPENDENCIES TARGET QmlTui::Core TARGET QmlTuiImage
)
target_link_libraries(my_app PRIVATE QmlTui::Core QmlTui::Image)
```

### Option 2: Installed Package (`find_package`)

```cmake
find_package(QmlTui 0.6 REQUIRED COMPONENTS Core)
find_package(QmlTuiImage 0.6 REQUIRED)
target_link_libraries(my_app PRIVATE QmlTui::Core QmlTui::Image)
```

## Standalone Build & Tests

```sh
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build -LE Demo --output-on-failure
```

To build against an installed `QmlTui` prefix and install `QmlTui.Image` (`QmlTuiImageConfig.cmake`):

```sh
cmake -S . -B build -G Ninja -DQMLTUI_USE_INSTALLED=ON -DCMAKE_PREFIX_PATH=/path/to/qmltui-prefix
cmake --build build
ctest --test-dir build -LE Demo --output-on-failure
cmake --install build --prefix /path/to/qmltui-prefix
```

## License

Source and build files in `QmlTui.Image` are **BSD-3-Clause**; documentation is **CC-BY-4.0**. See [`LICENSE.md`](../LICENSE.md).

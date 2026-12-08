# `QmlTui.Image`

Official raster image and sprite-sheet rendering add-on for [QmlTui](https://github.com/qmltui/qmltui).

`QmlTui.Image` brings `Image`, `AnimatedSprite`, and `qmltui::ImageProvider` / `qmltui::AsyncImageProvider` to QmlTui applications, rendering local files, `qrc:` resources, `http(s):` URLs, and in-memory `QImage` frames via **Kitty graphics**, **Sixel**, **Unicode HalfBlock**, **Braille**, or **ASCII** fallback—while keeping core `QmlTui` completely free of `Qt6::Gui`.

![QmlTui.Image Example](docs/assets/casts/hello_image.gif)

For full-featured showcases using `QmlTui.Image`, see [`file_manager`](https://github.com/qmltui/apps/tree/main/apps/file_manager) and [`qtape`](https://github.com/qmltui/apps/tree/main/apps/qtape) in [`qmltui/apps`](https://github.com/qmltui/apps).

## Documentation

- **[Overview & Quickstart](docs/index.md)** ([Online Portal](https://qmltui.github.io/addons/image/))
- **[`Image`](docs/image.md)**: Sources (`file:`, `qrc:`, `http(s):`, `image://`, `QImage`), render modes (`Auto`, `Kitty`, `Sixel`, `HalfBlock`, `Braille`, `ASCII`), `fillMode`, `sourceClipRect`, `smooth`, `alignment`, and `renderSize`.
- **[`AnimatedSprite`](docs/animatedsprite.md)**: Frame-grid sprite-sheet animations driven by QmlTui's `ClockTimer` (deterministic under `Runner` virtual time).
- **[`ImageProvider` / `AsyncImageProvider`](docs/imageprovider.md)**: C++ interfaces (`<QmlTui/Image/ImageProvider.h>`) serving synchronous or worker-thread `QImage` frames under custom `image://` URLs.

## Consuming via CMake `FetchContent`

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

Or with an installed package:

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
./build/examples/hello_image/image_hello
```

To build against an installed `QmlTui` prefix:

```sh
cmake -S . -B build -G Ninja -DQMLTUI_USE_INSTALLED=ON -DCMAKE_PREFIX_PATH=/path/to/qmltui-prefix
cmake --build build
ctest --test-dir build -LE Demo --output-on-failure
cmake --install build --prefix /path/to/qmltui-prefix
```

## License

Source and build files in `QmlTui.Image` are **BSD-3-Clause**; documentation is **CC-BY-4.0**. See [`LICENSE.md`](LICENSE.md).

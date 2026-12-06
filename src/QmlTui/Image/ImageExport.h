#pragma once

#include <QtCore/qglobal.h>

// Symbol visibility for QmlTui.Image. Static builds define QMLTUI_IMAGE_STATIC
// publicly; shared builds define QMLTUI_IMAGE_LIBRARY privately while compiling
// and expose Q_DECL_IMPORT to consumers.
#if defined(QMLTUI_IMAGE_STATIC)
#define QMLTUI_IMAGE_EXPORT
#elif defined(QMLTUI_IMAGE_LIBRARY)
#define QMLTUI_IMAGE_EXPORT Q_DECL_EXPORT
#else
#define QMLTUI_IMAGE_EXPORT Q_DECL_IMPORT
#endif

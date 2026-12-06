#pragma once

#include <QmlTui/Core/Items/Item.h>
#include <QmlTui/Core/Primitives/TextGridBuffer.h>

namespace qmltui::testing {

// Renders one frame via the public Item::renderSubtree() hook: layout pass,
// then paint pass.
inline void paintItem(Item& item, TextGridBuffer& buffer, int absX, int absY,
                      const ClipRect& clipRect = ClipRect()) {
    item.renderSubtree(buffer, absX, absY, clipRect);
}

inline void paintItem(Item* item, TextGridBuffer& buffer, int absX, int absY,
                      const ClipRect& clipRect = ClipRect()) {
    if (item) item->renderSubtree(buffer, absX, absY, clipRect);
}

} // namespace qmltui::testing

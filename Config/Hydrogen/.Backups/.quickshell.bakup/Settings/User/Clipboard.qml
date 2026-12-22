pragma Singleton

import QtQuick
import Quickshell

// User-configurable clipboard history settings.
Singleton {
    id: clipboard

    property int maxItems: 50
}

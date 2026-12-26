pragma Singleton

import QtQuick
import Quickshell

// User-configurable audio settings.
Singleton {
    id: audio

    // Default step used by volume up/down actions
    property real volumeStep: 0.05
}

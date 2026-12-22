pragma Singleton

import QtQuick
import Quickshell

// User-configurable media widget settings.
Singleton {
    id: media

    // How often the player position is polled while playing
    property int positionInterval: 1000
}

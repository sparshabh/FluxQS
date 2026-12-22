pragma Singleton

import QtQuick
import Quickshell

// User-configurable display / night light defaults.
Singleton {
    id: display

    property real defaultBrightness: 0.75
    property real minBrightness: 0.05
    property real brightnessStep: 0.05

    property int colorTemperature: 4500
    property int minColorTemperature: 2000
    property int maxColorTemperature: 6500

    // How long to wait before applying a burst of brightness changes
    property int applyDebounce: 120
}

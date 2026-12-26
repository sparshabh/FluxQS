pragma Singleton

import QtQuick
import Quickshell

QtObject {
    id: testmode

    // Master switch for testing laptop + desktop features together
    property bool enabled: false

    // Feature overrides (active when enabled === false)
    property bool forceBattery: false
    property bool forceCharging: false
    property int mockBatteryPercent: 100
    property bool forceTray: false
    property bool forceControlsActive: false

    // Helpers used by services/widgets
    readonly property bool showBattery: enabled && forceBattery
    readonly property bool showTray: enabled && forceTray
    readonly property bool showControlsActive: enabled && forceControlsActive
}

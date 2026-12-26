pragma Singleton

import QtQuick
import Quickshell

// Global Material Symbols icon service.
//
// Every icon in the shell comes from the Material Symbols Rounded variable
// font. Import this module and use either the semantic names below:
//
//     import qs.Services
//     Icon { name: Icons.search; size: 18 }
//
// or the font directly:
//
//     Text { font: Icons.font(18); text: Icons.search }
//
// Add new glyphs here (as `readonly property string`) so icon names stay in
// one place instead of being scattered as raw ligature strings.
Singleton {
    id: root

    // Font face used for every icon.
    readonly property string family: "Material Symbols Rounded"

    // Defaults used when a caller does not pass its own.
    readonly property int size: 20
    readonly property int weight: 400

    // Build the icon font at `pixelSize` (defaults to `size`).
    function font(pixelSize, fontWeight) {
        return Qt.font({
            family: root.family,
            pixelSize: pixelSize === undefined ? root.size : pixelSize,
            weight: fontWeight === undefined ? root.weight : fontWeight
        })
    }

    // ------------------------------------------------------------------
    // SVG overrides
    // ------------------------------------------------------------------
    // Glyphs listed here are rendered from Assets/Custom/*.svg instead of the
    // font. The SVGs keep their own colours and gradients; set
    // `iconTint: true` on a widget if a particular SVG should be themed.
    readonly property var svgFiles: ({
        "search": "search.svg",
        "overview": "overview.svg",
        "hydrogen": "hydrogen.svg",
        "ethernet": "ethernet.svg",
        "tray": "tray.svg"
    })

    // URL of the SVG override for `glyph`, or "" when the glyph uses the font.
    function svgSource(glyph) {
        const file = root.svgFiles[glyph]
        return file === undefined ? "" : Qt.resolvedUrl("../Assets/Custom/" + file)
    }

    // ------------------------------------------------------------------
    // Dock / launcher
    // ------------------------------------------------------------------
    readonly property string search: "search"
    readonly property string hydrogen: "hydrogen"
    readonly property string overview: "overview"
    readonly property string apps: "apps"
    readonly property string dashboard: "space_dashboard"
    readonly property string workspaces: "workspaces"
    readonly property string widgets: "widgets"
    readonly property string window: "window"
    readonly property string layers: "layers"

    // ------------------------------------------------------------------
    // Power / session
    // ------------------------------------------------------------------
    readonly property string power: "power_settings_new"
    readonly property string restart: "restart_alt"
    readonly property string logout: "logout"
    readonly property string lock: "lock"
    readonly property string sleep: "bedtime"

    // ------------------------------------------------------------------
    // Status indicators
    // ------------------------------------------------------------------
    readonly property string volumeUp: "volume_up"
    readonly property string volumeDown: "volume_down"
    readonly property string volumeMute: "volume_off"
    readonly property string microphone: "mic"
    readonly property string wifi: "wifi"
    readonly property string bluetooth: "bluetooth"
    readonly property string battery: "battery_full"
    readonly property string brightness: "brightness_6"
    readonly property string nightLight: "nightlight"
    readonly property string airplane: "airplanemode_active"
    readonly property string notifications: "notifications"
    readonly property string doNotDisturb: "do_not_disturb_on"

    // ------------------------------------------------------------------
    // Clock / weather
    // ------------------------------------------------------------------
    readonly property string clock: "schedule"
    readonly property string calendar: "calendar_month"
    readonly property string alarm: "alarm"
    readonly property string sunny: "sunny"
    readonly property string clearNight: "clear_night"
    readonly property string cloudy: "cloud"
    readonly property string fog: "foggy"
    readonly property string partlyCloudy: "partly_cloudy_day"
    readonly property string partlyCloudyNight: "partly_cloudy_night"
    readonly property string rain: "rainy"
    readonly property string snow: "weather_snowy"
    readonly property string thunderstorm: "thunderstorm"

    // ------------------------------------------------------------------
    // Media
    // ------------------------------------------------------------------
    readonly property string play: "play_arrow"
    readonly property string pause: "pause"
    readonly property string stop: "stop"
    readonly property string previous: "skip_previous"
    readonly property string next: "skip_next"

    // ------------------------------------------------------------------
    // General UI
    // ------------------------------------------------------------------
    readonly property string close: "close"
    readonly property string check: "check"
    readonly property string add: "add"
    readonly property string remove: "remove"
    readonly property string more: "more_vert"
    readonly property string settings: "settings"
    readonly property string tune: "tune"
    readonly property string expandMore: "expand_more"
    readonly property string chevronLeft: "chevron_left"
    readonly property string chevronRight: "chevron_right"
    readonly property string chevronUp: "chevron_up"
    readonly property string chevronDown: "chevron_down"
}

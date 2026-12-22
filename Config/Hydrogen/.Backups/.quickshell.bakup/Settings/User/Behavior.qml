pragma Singleton

import QtQuick
import Quickshell

// User-configurable applications and interaction behaviour.
Singleton {
    id: behavior

    // ------------------------------------------------------------------
    // Applications (kept in sync with ~/.config/hypr/variables.lua)
    // ------------------------------------------------------------------
    property string terminal: "kitty"
    property string browser: "firefox"
    property string editor: "codium"
    property string fileManager: "nautilus"
    property string menu: "rofi -show drun"

    // ------------------------------------------------------------------
    // Actions
    // ------------------------------------------------------------------
    property string lockCommand: "loginctl lock-session"   // empty = lock action disabled
    property string powerMenuCommand: "wlogout -b 5"
    property string screenshotCommand: "mkdir -p \"$HOME/Pictures/Screenshots\" && (hyprshot -m region -o \"$HOME/Pictures/Screenshots\" || grim -g \"$(slurp)\" - | wl-copy)"
    property string screenshotFullCommand: "mkdir -p \"$HOME/Pictures/Screenshots\" && (hyprshot -m output -o \"$HOME/Pictures/Screenshots\" || grim - | wl-copy)"

    // ------------------------------------------------------------------
    // Interaction
    // ------------------------------------------------------------------
    property bool closeOnEscape: true
    property bool scrollOnBarChangesWorkspace: true
    property int notificationTimeoutMs: 5000
    property int tooltipDelay: 400
}

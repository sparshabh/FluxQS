pragma Singleton

import QtQuick
import Quickshell

// System / environment values.
//
// These are detected from the running session or describe the machine.
// They are grouped here so shell code never has to guess (and so they can be
// overridden in one place if the detection is wrong). User preferences such
// as which terminal to launch belong in Settings/User/Behavior.qml instead.
Singleton {
    id: shell

    // ------------------------------------------------------------------
    // Session
    // ------------------------------------------------------------------
    readonly property string sessionType: Quickshell.env("XDG_SESSION_TYPE") || "wayland"
    readonly property bool isWayland: sessionType === "wayland"
    readonly property string desktop: Quickshell.env("XDG_CURRENT_DESKTOP") || "Hyprland"
    readonly property bool isHyprland: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "") !== ""
    readonly property string user: Quickshell.env("USER") || ""

    // ------------------------------------------------------------------
    // Directories
    // ------------------------------------------------------------------
    readonly property string home: Quickshell.env("HOME") || ("/home/" + user)
    readonly property string config: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")
    readonly property string state: Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")
    readonly property string cache: Quickshell.env("XDG_CACHE_HOME") || (home + "/.cache")
    readonly property string data: Quickshell.env("XDG_DATA_HOME") || (home + "/.local/share")

    readonly property string pictures: home + "/Pictures"
    readonly property string screenshots: pictures + "/Screenshots"
    readonly property string wallpapers: pictures + "/Wallpapers"
    readonly property string downloads: home + "/Downloads"
    readonly property string documents: home + "/Documents"
    readonly property string music: home + "/Music"
    readonly property string videos: home + "/Videos"

    // Config locations owned by this shell.
    readonly property string shellConfig: config + "/quickshell"
    readonly property string generatedColors: config + "/Hydrogen/Colors/Colors/quickshell/quickshell.json"
}

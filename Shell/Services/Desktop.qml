pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower

import qs.Settings.User as UserSettings

Singleton {
    id: desktop

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery ? battery.isLaptopBattery : false
    readonly property bool isBatteryPowered: UPower.onBattery
    readonly property real batteryPercentage: battery ? battery.percentage : 0.0
    readonly property bool charging: battery ? (battery.state === UPowerDeviceState.Charging) : false

    readonly property int powerProfile: PowerProfiles.profile
    readonly property bool hasPerformanceProfile: PowerProfiles.hasPerformanceProfile

    function setPowerProfile(profile) {
        PowerProfiles.profile = profile
    }

    function lock() {
        const cmd = UserSettings.Behavior.lockCommand
        if (!cmd) return
        Quickshell.execDetached(["sh", "-c", cmd])
    }

    function suspend() {
        Quickshell.execDetached(["systemctl", "suspend"])
    }

    function reboot() {
        Quickshell.execDetached(["systemctl", "reboot"])
    }

    function poweroff() {
        Quickshell.execDetached(["systemctl", "poweroff"])
    }

    function logout() {
        Hyprland.dispatch("exit")
    }

    function screenshotRegion() {
        const cmd = UserSettings.Behavior.screenshotCommand
        if (!cmd) return
        Quickshell.execDetached(["sh", "-c", cmd])
    }

    function screenshotFull() {
        const cmd = UserSettings.Behavior.screenshotFullCommand
        if (!cmd) return
        Quickshell.execDetached(["sh", "-c", cmd])
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.Settings

QtObject {
    id: batteryService

    readonly property var _displayDev: UPower.displayDevice

    readonly property var activeDevice: {
        if (_displayDev && _displayDev.isPresent && _displayDev.type !== UPowerDeviceType.Unknown) {
            return _displayDev
        }
        const devs = UPower.devices ? UPower.devices.values : []
        for (let i = 0; i < devs.length; i++) {
            const d = devs[i]
            const path = String(d && d.nativePath ? d.nativePath : "")
            if (d && d.isPresent && d.type !== UPowerDeviceType.Unknown && !path.includes("/bluez/")) {
                return d
            }
        }
        return null
    }

    readonly property bool hasRealBattery: activeDevice !== null
    readonly property bool available: hasRealBattery || Testmode.showBattery

    readonly property int percentage: {
        if (hasRealBattery) {
            return Math.max(0, Math.min(100, Math.round(activeDevice.percentage * 100)))
        }
        return Testmode.showBattery ? Math.max(0, Math.min(100, Testmode.mockBatteryPercent)) : 0
    }

    readonly property bool charging: {
        if (hasRealBattery) {
            return activeDevice.state === UPowerDeviceState.Charging ||
                   activeDevice.state === UPowerDeviceState.PendingCharge
        }
        return Testmode.showBattery && Testmode.forceCharging
    }

    readonly property bool isLaptop: hasRealBattery ? activeDevice.isLaptopBattery : Testmode.showBattery

    readonly property string iconName: {
        if (!available) return "battery_unknown"
        if (charging) return "bolt"
        if (percentage >= 90) return "battery_full"
        if (percentage >= 60) return "battery_5_bar"
        if (percentage >= 30) return "battery_3_bar"
        return "battery_1_bar"
    }
}

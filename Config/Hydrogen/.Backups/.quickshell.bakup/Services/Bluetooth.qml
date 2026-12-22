pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth as QsBt

Singleton {
    id: bluetooth

    readonly property var adapter: QsBt.Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool powered: adapter ? adapter.enabled : false
    readonly property bool scanning: adapter ? adapter.discovering : false

    readonly property var devices: QsBt.Bluetooth.devices ? QsBt.Bluetooth.devices.values : []
    readonly property var connectedDevices: devices.filter(d => d && d.connected)
    readonly property var pairedDevices: devices.filter(d => d && d.paired)

    function togglePower() {
        if (!adapter) return
        adapter.enabled = !adapter.enabled
    }

    function setScanning(enabled) {
        if (!adapter) return
        adapter.discovering = !!enabled
    }

    function connectDevice(macOrDevice) {
        const dev = _findDevice(macOrDevice)
        if (dev) dev.connect()
    }

    function disconnectDevice(macOrDevice) {
        const dev = _findDevice(macOrDevice)
        if (dev) dev.disconnect()
    }

    function pairDevice(macOrDevice) {
        const dev = _findDevice(macOrDevice)
        if (dev) dev.pair()
    }

    function forgetDevice(macOrDevice) {
        const dev = _findDevice(macOrDevice)
        if (dev) dev.forget()
    }

    function _findDevice(macOrDevice) {
        if (!macOrDevice) return null
        if (typeof macOrDevice === "object") return macOrDevice
        const needle = String(macOrDevice).toLowerCase()
        for (let i = 0; i < devices.length; i++) {
            const d = devices[i]
            if (d && d.address && d.address.toLowerCase() === needle)
                return d
        }
        return null
    }
}

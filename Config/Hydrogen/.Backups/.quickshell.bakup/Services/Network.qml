pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking as QsNet

Singleton {
    id: network

    readonly property var wifiDevice: {
        const devs = QsNet.Networking.devices ? QsNet.Networking.devices.values : []
        for (let i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === QsNet.DeviceType.Wifi)
                return devs[i]
        }
        return null
    }

    readonly property var wiredDevice: {
        const devs = QsNet.Networking.devices ? QsNet.Networking.devices.values : []
        for (let i = 0; i < devs.length; i++) {
            if (devs[i] && devs[i].type === QsNet.DeviceType.Wired)
                return devs[i]
        }
        return null
    }

    readonly property bool wifiAvailable: wifiDevice !== null
    readonly property bool wifiEnabled: QsNet.Networking.wifiEnabled
    readonly property bool scanning: wifiDevice ? wifiDevice.scannerEnabled : false

    readonly property var _activeWifiNetwork: {
        if (!wifiDevice || !wifiDevice.networks) return null
        const nets = wifiDevice.networks.values
        for (let i = 0; i < nets.length; i++) {
            if (nets[i] && nets[i].connected)
                return nets[i]
        }
        return null
    }

    readonly property bool connected: (wifiDevice && wifiDevice.connected)
        || (wiredDevice && wiredDevice.connected)
        || false

    readonly property string connectionType: {
        if (wifiDevice && wifiDevice.connected) return "wifi"
        if (wiredDevice && wiredDevice.connected) return "ethernet"
        return "none"
    }

    readonly property string connectivity: QsNet.NetworkConnectivity.toString(QsNet.Networking.connectivity)
    readonly property string ssid: _activeWifiNetwork ? _activeWifiNetwork.name : ""
    readonly property int signalStrength: {
        if (!_activeWifiNetwork) return 0
        const s = _activeWifiNetwork.signalStrength
        return Math.round(s <= 1.0 ? s * 100 : s)
    }

    readonly property var accessPoints: {
        if (!wifiDevice || !wifiDevice.networks) return []
        const nets = wifiDevice.networks.values
        const list = []
        for (let i = 0; i < nets.length; i++) {
            const n = nets[i]
            if (!n || !n.name) continue
            const sig = n.signalStrength <= 1.0 ? Math.round(n.signalStrength * 100) : Math.round(n.signalStrength)
            list.push({
                ssid: n.name,
                signalStrength: sig,
                connected: n.connected,
                known: n.known,
                security: QsNet.WifiSecurityType.toString(n.security),
                stateChanging: n.stateChanging,
                network: n
            })
        }
        list.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            return b.signalStrength - a.signalStrength
        })
        return list
    }

    function toggleWifi() {
        QsNet.Networking.wifiEnabled = !QsNet.Networking.wifiEnabled
    }

    function scan() {
        if (!wifiDevice) return
        wifiDevice.scannerEnabled = true
    }

    function stopScan() {
        if (!wifiDevice) return
        wifiDevice.scannerEnabled = false
    }

    function connectWifi(targetSsid, password) {
        if (!wifiDevice || !wifiDevice.networks || !targetSsid) return
        const nets = wifiDevice.networks.values
        for (let i = 0; i < nets.length; i++) {
            const n = nets[i]
            if (n && n.name === targetSsid) {
                if (password && password.length > 0) {
                    n.connectWithPsk(password)
                } else {
                    n.connect()
                }
                return
            }
        }
    }

    function disconnectWifi() {
        if (_activeWifiNetwork) _activeWifiNetwork.disconnect()
    }
}

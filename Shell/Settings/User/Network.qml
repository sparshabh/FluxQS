pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // "" = auto-detect active interface, or set e.g. "wlan0" / "enp3s0"
    property string interfaceName: ""
    property int pollIntervalMs: 5000
}

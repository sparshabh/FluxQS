pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.Settings.User

Singleton {
    id: root

    readonly property string overrideInterface: (typeof NetworkSettings !== "undefined" && NetworkSettings.interfaceName)
        ? NetworkSettings.interfaceName.trim()
        : ""

    property string detectedInterface: ""
    readonly property string interfaceName: overrideInterface !== "" ? overrideInterface : detectedInterface

    property string interfaceType: "none" // "ethernet" | "wifi" | "none"
    property bool hasEthernet: interfaceType === "ethernet"
    property bool wifiConnected: interfaceType === "wifi"
    property int wifiSignal: 0
    property bool connected: hasEthernet || wifiConnected

    readonly property string iconName: {
        if (hasEthernet) return "ethernet"
        if (!wifiConnected) return "signal_wifi_0_bar"
        if (wifiSignal < 25) return "network_wifi_1_bar"
        if (wifiSignal < 50) return "network_wifi_2_bar"
        if (wifiSignal < 75) return "network_wifi_3_bar"
        return "signal_wifi_4_bar"
    }

    onOverrideInterfaceChanged: detectProc.running = true

    Process {
        id: detectProc
        command: [
            "sh", "-c",
            "iface='" + root.overrideInterface.replace(/'/g, "'\\''") + "'; " +
            "if [ -z \"$iface\" ]; then " +
            "  iface=$(ip -o route show default 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i==\"dev\"){print $(i+1); exit}}'); " +
            "fi; " +
            "if [ -z \"$iface\" ] || [ ! -d \"/sys/class/net/$iface\" ]; then " +
            "  echo 'none||0'; exit 0; " +
            "fi; " +
            "oper=$(cat /sys/class/net/$iface/operstate 2>/dev/null); " +
            "if [ -d \"/sys/class/net/$iface/wireless\" ] || [ -d \"/sys/class/net/$iface/phy80211\" ]; then " +
            "  sig=$(awk 'NR==3{gsub(/\\./,\"\",$3); print int($3*100/70)}' /proc/net/wireless 2>/dev/null); " +
            "  [ -z \"$sig\" ] && sig=$(nmcli -t -f DEVICE,ACTIVE,SIGNAL dev wifi 2>/dev/null | awk -F: -v d=\"$iface\" '$1==d && $2==\"yes\"{print $3; exit}'); " +
            "  [ -z \"$sig\" ] && sig=0; " +
            "  [ \"$sig\" -gt 100 ] 2>/dev/null && sig=100; " +
            "  if [ \"$oper\" = \"up\" ] || [ \"$sig\" -gt 0 ]; then echo \"wifi|$iface|$sig\"; else echo \"none|$iface|0\"; fi; " +
            "else " +
            "  if [ \"$oper\" = \"up\" ]; then echo \"ethernet|$iface|0\"; else echo \"none|$iface|0\"; fi; " +
            "fi"
        ]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split("|")
                const type = parts[0] ?? "none"
                const iface = parts[1] ?? ""
                const sig = parseInt(parts[2] ?? "0", 10)

                root.detectedInterface = iface
                root.interfaceType = (type === "ethernet" || type === "wifi") ? type : "none"
                root.wifiSignal = (type === "wifi" && !isNaN(sig)) ? sig : 0
            }
        }
    }

    Timer {
        interval: (typeof NetworkSettings !== "undefined" && NetworkSettings.pollIntervalMs)
            ? NetworkSettings.pollIntervalMs
            : 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: detectProc.running = true
    }
}

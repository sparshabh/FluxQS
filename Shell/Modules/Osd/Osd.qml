import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Components
import qs.Services

Scope {
    id: osdScope

    property bool shown: false
    property string osdTitle: "Volume"
    property string osdSubtitle: "0"
    property string osdIcon: "volume_down"
    property real osdProgress: 0
    property bool audioMuted: false
    property int audioVolume: 0
    property int brightnessPct: -1
    property bool initialized: false
    property bool ceremonySuppressed: false

    readonly property color cSurface: Colors.surface_container_lowest
    readonly property color cOutline: Colors.outline_variant
    readonly property color cOnSurface: Colors.on_surface
    readonly property color cAccent: osdScope.audioMuted ? Colors.error : Colors.primary

    function triggerOsd(title, subtitle, icon, progress, muted) {
        muted = Boolean(muted)
        osdTitle = title
        osdSubtitle = subtitle
        osdIcon = icon
        osdProgress = progress
        audioMuted = muted
        shown = true
        hideTimer.restart()
    }

    function showServiceState() {
        if (OSD.mode === "brightness") {
            const pct = Math.round(Math.max(0, Math.min(1, Number(OSD.brightness) || 0)) * 100)
            triggerOsd("Brightness", String(pct), "brightness_6", pct / 100, false)
            return
        }
        const pct = Math.round(Math.max(0, Math.min(1, Number(OSD.volume) || 0)) * 100)
        const muted = Boolean(OSD.muted)
        const icon = muted ? "volume_off" : (pct === 0 ? "volume_mute" : (pct < 50 ? "volume_down" : "volume_up"))
        triggerOsd(muted ? "Muted" : "Volume", muted ? "Muted" : String(pct), icon, muted ? 0 : Math.min(1, Number(OSD.volume) || 0), muted)
    }

    Connections {
        target: OSD
        function onVisibleChanged() { if (OSD.visible) osdScope.showServiceState() }
        function onModeChanged() { if (OSD.visible) osdScope.showServiceState() }
        function onVolumeChanged() { if (OSD.visible) osdScope.showServiceState() }
        function onMutedChanged() { if (OSD.visible) osdScope.showServiceState() }
        function onBrightnessChanged() { if (OSD.visible) osdScope.showServiceState() }
    }

    Timer {
        id: hideTimer
        interval: OSD.hideDelayMs
        repeat: false
        onTriggered: osdScope.shown = false
    }

    Process {
        id: statePoll
        command: [
            "sh", "-c",
            "vol_line=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || pactl get-sink-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null); " +
            "mute_line=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || pactl get-sink-mute @DEFAULT_AUDIO_SINK@ 2>/dev/null); " +
            "bl_cur=$(cat /sys/class/backlight/*/brightness 2>/dev/null | head -n1); " +
            "bl_max=$(cat /sys/class/backlight/*/max_brightness 2>/dev/null | head -n1); " +
            "echo \"$vol_line|$mute_line|$bl_cur|$bl_max\""
        ]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split("|")
                if (parts.length < 2) return
                const audioBlob = parts[0] + "|" + (parts[1] || "")
                let nextVol = osdScope.audioVolume
                const volMatch = audioBlob.match(/Volume:\s*([0-9.]+)/)
                if (volMatch) nextVol = Math.round(parseFloat(volMatch[1]) * 100)
                else {
                    const pctMatch = audioBlob.match(/(\d+)%/)
                    if (pctMatch) nextVol = parseInt(pctMatch[1], 10)
                }
                const nextMuted = /MUTED|yes/i.test(audioBlob)

                const cur = parseFloat(parts[2] || "")
                const max = parseFloat(parts[3] || "")
                const hasBl = !isNaN(cur) && !isNaN(max) && max > 0
                const nextBl = hasBl ? Math.round((cur / max) * 100) : osdScope.brightnessPct

                if (!osdScope.initialized) {
                    osdScope.audioVolume = nextVol
                    osdScope.audioMuted = nextMuted
                    osdScope.brightnessPct = nextBl
                    osdScope.initialized = true
                    return
                }
                if (hasBl && nextBl !== osdScope.brightnessPct) {
                    osdScope.brightnessPct = nextBl
                    osdScope.triggerOsd("Brightness", String(nextBl), "brightness_6", Math.max(0, Math.min(1, nextBl / 100)), false)
                } else if (nextMuted !== osdScope.audioMuted || nextVol !== osdScope.audioVolume) {
                    osdScope.audioMuted = nextMuted
                    osdScope.audioVolume = nextVol
                    const icon = nextMuted ? "volume_off" : (nextVol === 0 ? "volume_mute" : (nextVol < 50 ? "volume_down" : "volume_up"))
                    osdScope.triggerOsd(nextMuted ? "Muted" : "Volume", nextMuted ? "Muted" : String(nextVol), icon, nextMuted ? 0 : Math.min(1, nextVol / 100), nextMuted)
                }
            }
        }
    }

    Timer {
        interval: 180
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!statePoll.running) statePoll.running = true
    }

    PanelWindow {
        visible: osdScope.shown && !osdScope.ceremonySuppressed
        anchors { bottom: true; right: true
            left: true
        }
        margins { bottom: 64; right: 20 }
        implicitWidth: 292
        implicitHeight: 80
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-osd"

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: 268
            height: 58
            radius: 14
            color: Qt.rgba(osdScope.cSurface.r, osdScope.cSurface.g, osdScope.cSurface.b, 0.96)
            border.width: 1
            border.color: Qt.rgba(osdScope.cOutline.r, osdScope.cOutline.g, osdScope.cOutline.b, 0.35)

            Row {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 14

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    horizontalAlignment: Text.AlignHCenter
                    text: osdScope.osdIcon
                    color: osdScope.cOnSurface
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 26
                    font.variableAxes: ({ "FILL": 1, "GRAD": 0, "opsz": 24 })
}

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 44
                    spacing: 6

                    Item {
                        width: parent.width
                        height: 22
                        Text { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: osdScope.osdTitle; color: osdScope.cOnSurface; font.family: "Google Sans Flex"; font.pixelSize: 16; font.weight: Font.Medium }
                        Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: osdScope.osdSubtitle; color: osdScope.cOnSurface; font.family: "Google Sans Flex"; font.pixelSize: 16; font.weight: Font.Medium }
                    }

                    Item {
                        id: barWrap
                        width: parent.width
                        height: 10
                        readonly property int dotSize: 7
                        readonly property int gap: 12
                        readonly property real usable: Math.max(0, width - dotSize - gap)
                        readonly property real activeW: osdScope.osdProgress <= 0.001 ? 0 : Math.max(8, usable * osdScope.osdProgress)
                        readonly property real trackX: activeW + gap
                        readonly property real trackW: Math.max(0, usable - activeW)

                        Rectangle {
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: barWrap.activeW
                            height: 6
                            radius: 3
                            visible: width > 0
                            color: osdScope.cAccent
                        }
                        Rectangle {
                            x: barWrap.trackX
                            anchors.verticalCenter: parent.verticalCenter
                            width: barWrap.trackW
                            height: 6
                            radius: 3
                            visible: width > 0
                            color: Qt.rgba(osdScope.cAccent.r, osdScope.cAccent.g, osdScope.cAccent.b, 0.28)
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: barWrap.dotSize
                            height: barWrap.dotSize
                            radius: barWrap.dotSize / 2
                            color: osdScope.cAccent
                        }
                    }
                }
            }
        }
    }

    // LOCK_MEDIA_OSD_HOOK
    property bool capsState: false
    property bool numState: false
    property string mediaState: ""
    property bool lockInitialized: false

    Process {
        id: lockMediaProc
        running: true
        command: ["/home/sparsha/.config/quickshell/Modules/Osd/LockMediaWatch.sh"]
        stdout: SplitParser {
            onRead: line => {
                const parts = line.trim().split("|");
                if (parts.length < 3) return;
                const nextCaps = parts[0] === "1";
                const nextNum = parts[1] === "1";
                const nextMedia = parts.slice(2).join("|");
                if (!osdScope.lockInitialized) {
                    osdScope.capsState = nextCaps;
                    osdScope.numState = nextNum;
                    osdScope.mediaState = nextMedia;
                    osdScope.lockInitialized = true;
                    return;
                }
                if (nextCaps !== osdScope.capsState) {
                    osdScope.capsState = nextCaps;
                    osdScope.triggerOsd("Caps Lock", nextCaps ? "On" : "Off", nextCaps ? "󰪛" : "󰪜", nextCaps ? 1 : 0, false);
                }
                if (nextNum !== osdScope.numState) {
                    osdScope.numState = nextNum;
                    osdScope.triggerOsd("Num Lock", nextNum ? "On" : "Off", nextNum ? "󰎠" : "󰎡", nextNum ? 1 : 0, false);
                }
            }
        }
    }
}

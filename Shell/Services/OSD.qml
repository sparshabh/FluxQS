pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property real volume: 0.0
    property bool muted: false
    property real brightness: 0.0
    property string mode: "volume" // "volume" | "brightness"
    property bool visible: false
    property int hideDelayMs: 1800
    property bool refreshVolumeAfterCmd: false

    function show(newMode) {
        if (newMode) root.mode = newMode
        root.visible = true
        hideTimer.restart()
    }

    function refreshVolume() {
        volProc.running = true
    }

    function refreshBrightness() {
        brightProc.running = true
    }

    function refreshAll() {
        refreshVolume()
        refreshBrightness()
    }

    function setVolume(value) {
        const clamped = Math.max(0, Math.min(1, value))
        root.volume = clamped
        cmdProc.command = [
            "sh", "-c",
            'command -v wpctl >/dev/null 2>&1 || exit 0; wpctl set-volume @DEFAULT_AUDIO_SINK@ "$1"',
            "_", clamped.toFixed(2)
        ]
        cmdProc.running = true
        show("volume")
    }

    function toggleMute() {
        cmdProc.command = [
            "sh", "-c",
            'command -v wpctl >/dev/null 2>&1 || exit 0; wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle'
        ]
        root.refreshVolumeAfterCmd = true
        cmdProc.running = true
        show("volume")
    }

    function setBrightness(value) {
        const clamped = Math.max(0, Math.min(1, value))
        const pct = Math.round(clamped * 100)
        root.brightness = clamped
        cmdProc.command = [
            "sh", "-c",
            'if [ -z "$(ls -A /sys/class/backlight 2>/dev/null)" ] && command -v ddcutil >/dev/null 2>&1; then ddcutil --bus 12 --noverify --sleep-multiplier 0.2 setvcp 10 "$1" >/dev/null 2>&1 || true; elif command -v brightnessctl >/dev/null 2>&1; then brightnessctl -c backlight set "$1" >/dev/null 2>&1 || true; fi',
            "_", pct + "%"
        ]
        cmdProc.running = true
        show("brightness")
    }

    Timer {
        id: hideTimer
        interval: root.hideDelayMs
        repeat: false
        onTriggered: root.visible = false
    }

    Process {
        id: cmdProc
        command: []
        onExited: (code, status) => {
            if (root.refreshVolumeAfterCmd) {
                root.refreshVolumeAfterCmd = false
                refreshVolume()
            }
        }
    }

    Process {
        id: volProc
        command: ["sh", "-c", 'command -v wpctl >/dev/null 2>&1 || exit 0; wpctl get-volume @DEFAULT_AUDIO_SINK@']
        stdout: SplitParser {
            onRead: line => {
                const mutedMatch = line.includes("[MUTED]")
                const numMatch = line.match(/([0-9]+(?:\.[0-9]+)?)/)
                root.muted = mutedMatch
                if (numMatch) {
                    root.volume = Math.max(0, Math.min(1, parseFloat(numMatch[1])))
                }
            }
        }
    }

    Process {
        id: brightProc
        command: ["sh", "-c", 'command -v brightnessctl >/dev/null 2>&1 || exit 0; brightnessctl -m']
        stdout: SplitParser {
            onRead: line => {
                const parts = line.split(",")
                if (parts.length >= 4) {
                    const pct = parseFloat(parts[3].replace("%", ""))
                    if (!isNaN(pct)) {
                        root.brightness = Math.max(0, Math.min(1, pct / 100))
                    }
                }
            }
        }
    }

    Component.onCompleted: refreshAll()
}

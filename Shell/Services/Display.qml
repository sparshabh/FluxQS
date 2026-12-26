pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.Settings.User as UserSettings

Singleton {
    id: display

    property real brightness: UserSettings.Display.defaultBrightness
    property bool brightnessSupported: false
    property string brightnessBackend: ""   // "backlight", "ddcutil", or ""

    property bool nightLight: false
    property bool nightLightSupported: false
    property string nightLightBackend: ""   // "hyprsunset", "wlsunset", "gammastep", or ""
    property int colorTemperature: UserSettings.Display.colorTemperature
    property real contrastBoost: 0.0

    property int _pendingBrightnessPct: -1

    function setBrightness(val) {
        const clamped = Math.max(UserSettings.Display.minBrightness, Math.min(1.0, Number(val)))
        brightness = clamped
        if (!brightnessSupported) return
        _pendingBrightnessPct = Math.round(clamped * 100)
        brightnessDebounce.restart()
    }

    function stepBrightness(delta) {
        setBrightness(brightness + (delta === undefined ? UserSettings.Display.brightnessStep : delta))
    }

    function toggleNightLight() {
        setNightLight(!nightLight)
    }

    function setNightLight(enabled) {
        if (!nightLightSupported) {
            nightLight = false
            return
        }
        nightLight = !!enabled
        _applyNightLight()
    }

    function setColorTemperature(tempK) {
        colorTemperature = Math.max(UserSettings.Display.minColorTemperature,
            Math.min(UserSettings.Display.maxColorTemperature, Math.round(Number(tempK))))
        if (nightLight && nightLightSupported) {
            _applyNightLight()
        }
    }

    function refresh() {
        if (brightnessBackend === "backlight" && !readBacklightProcess.running) {
            readBacklightProcess.running = true
        } else if (brightnessBackend === "ddcutil" && !readDdcProcess.running) {
            readDdcProcess.running = true
        }
    }

    function _applyNightLight() {
        if (nightLightBackend === "hyprsunset") {
            if (nightLight) {
                Quickshell.execDetached([
                    "sh", "-c",
                    "pgrep -x hyprsunset >/dev/null || hyprsunset >/dev/null 2>&1 & " +
                    "sleep 0.2; hyprctl hyprsunset temperature " + colorTemperature
                ])
            } else {
                Quickshell.execDetached(["sh", "-c", "hyprctl hyprsunset identity >/dev/null 2>&1 || pkill -x hyprsunset || true"])
            }
        } else if (nightLightBackend === "wlsunset") {
            if (nightLight) {
                Quickshell.execDetached(["sh", "-c", "pkill -x wlsunset; wlsunset -T " + colorTemperature + " -t " + (colorTemperature - 1) + " &"])
            } else {
                Quickshell.execDetached(["pkill", "-x", "wlsunset"])
            }
        } else if (nightLightBackend === "gammastep") {
            if (nightLight) {
                Quickshell.execDetached(["sh", "-c", "pkill -x gammastep; gammastep -O " + colorTemperature + " &"])
            } else {
                Quickshell.execDetached(["sh", "-c", "pkill -x gammastep; gammastep -x >/dev/null 2>&1 || true"])
            }
        }
    }

    Timer {
        id: brightnessDebounce
        interval: UserSettings.Display.applyDebounce
        repeat: false
        onTriggered: {
            if (display._pendingBrightnessPct < 0) return
            const pct = display._pendingBrightnessPct
            display._pendingBrightnessPct = -1
            if (display.brightnessBackend === "backlight") {
                setBrightnessProcess.command = ["brightnessctl", "-c", "backlight", "set", pct + "%"]
                setBrightnessProcess.running = true
            } else if (display.brightnessBackend === "ddcutil") {
                setBrightnessProcess.command = ["ddcutil", "--bus", "12", "--noverify", "--sleep-multiplier", "0.2", "setvcp", "10", String(pct)]
                setBrightnessProcess.running = true
            }
        }
    }

    Process {
        id: detectProcess
        command: [
            "sh", "-c",
            "if [ -n \"$(ls -A /sys/class/backlight 2>/dev/null)\" ] && command -v brightnessctl >/dev/null 2>&1; then " +
            "  echo 'B:backlight'; " +
            "elif command -v ddcutil >/dev/null 2>&1; then " +
            "  echo 'B:ddcutil'; " +
            "else " +
            "  echo 'B:none'; " +
            "fi; " +
            "if command -v hyprsunset >/dev/null 2>&1; then echo 'N:hyprsunset'; " +
            "elif command -v wlsunset >/dev/null 2>&1; then echo 'N:wlsunset'; " +
            "elif command -v gammastep >/dev/null 2>&1; then echo 'N:gammastep'; " +
            "else echo 'N:none'; fi"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim()
                    if (line.startsWith("B:")) {
                        const b = line.slice(2)
                        display.brightnessBackend = (b === "none") ? "" : b
                        display.brightnessSupported = (b !== "none")
                    } else if (line.startsWith("N:")) {
                        const n = line.slice(2)
                        display.nightLightBackend = (n === "none") ? "" : n
                        display.nightLightSupported = (n !== "none")
                    }
                }
                display.refresh()
            }
        }
    }

    Process {
        id: readBacklightProcess
        command: ["brightnessctl", "-c", "backlight", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                // format: device,class,current,percent%,max
                const parts = this.text.trim().split(",")
                if (parts.length >= 4) {
                    const pct = parseFloat(parts[3].replace("%", ""))
                    if (!isNaN(pct)) {
                        display.brightness = Math.max(UserSettings.Display.minBrightness, Math.min(1.0, pct / 100.0))
                    }
                }
            }
        }
    }

    Process {
        id: readDdcProcess
        command: ["ddcutil", "getvcp", "10", "--brief"]
        stdout: StdioCollector {
            onStreamFinished: {
                // format: VCP 10 C <current> <max>
                const parts = this.text.trim().split(/\s+/)
                if (parts.length >= 5) {
                    const cur = parseFloat(parts[3])
                    const max = parseFloat(parts[4])
                    if (!isNaN(cur) && !isNaN(max) && max > 0) {
                        display.brightness = Math.max(UserSettings.Display.minBrightness, Math.min(1.0, cur / max))
                    }
                }
            }
        }
    }

    Process {
        id: setBrightnessProcess
    }

    Component.onCompleted: detectProcess.running = true
}

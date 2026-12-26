pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: pos

    readonly property real clockFallbackX: 80
    readonly property real clockFallbackY: 70
    readonly property real weatherX: 80
    readonly property real weatherY: 290
    readonly property real greetingX: 80
    readonly property real greetingY: 502
    readonly property real mediaX: 80
    readonly property real mediaY: 654
    readonly property real calendarAnchorRightMargin: 80
    readonly property real calendarAnchorTopY: 90

    property real clockRatioX: 0.58
    property real clockRatioY: 0.12
    property real clockLuminance: 0.2
    property color clockForeground: "#f5f7fb"
    property string wallpaperPath: ""
    property real _lastW: 1920
    property real _lastH: 1080
    property string pendingPath: ""
    property real pendingRelW: 0.22
    property real pendingRelH: 0.18

    readonly property var _proc: Process {
        id: scorer
        running: false

        stdout: SplitParser {
            onRead: data => {
                const line = data.trim()
                if (!line) return
                try {
                    const res = JSON.parse(line)
                    if (typeof res.x === "number") pos.clockRatioX = Math.max(0.03, Math.min(0.85, res.x))
                    if (typeof res.luminance === "number") pos.clockLuminance = res.luminance;
                    if (typeof res.fg === "string") pos.clockForeground = res.fg
                    else if (typeof res.luminance === "number") pos.clockForeground = res.luminance > 0.52 ? "#12151c" : "#f5f7fb"
                } catch (e) {
                    console.warn("Positions: failed to parse scorer output:", line, e)
                }
            }
        }

        stderr: SplitParser {
            onRead: data => {
                const line = data.trim()
                if (line) console.warn("Positions: scorer stderr:", line)
            }
        }

        onExited: code => {
            if (code !== 0) console.warn("Positions: scorer exited with code", code)
            if (pos.pendingPath && pos.pendingPath !== pos.wallpaperPath) {
                const nextPath = pos.pendingPath
                const nextW = pos.pendingRelW
                const nextH = pos.pendingRelH
                pos.pendingPath = ""
                pos.startScorer(nextPath, nextW, nextH)
            }
        }
    }

    function startScorer(path, relW, relH) {
        wallpaperPath = path
        scorer.command = [
            "python3",
            Quickshell.shellDir + "/Scripts/clock_placement.py",
            path,
            String(relW || 0.22),
            String(relH || 0.18),
            String(pos._lastW || 1920),
            String(pos._lastH || 1080)
        ]
        scorer.running = false
        scorer.running = true
    }

    function updateClockForWallpaper(path, relW, relH, screenW, screenH) {
        if (!path) return
        if (scorer.running) {
            pendingPath = path
            pendingRelW = relW || 0.22
            pendingRelH = relH || 0.18
            return
        }
        startScorer(path, relW, relH)
    }
}

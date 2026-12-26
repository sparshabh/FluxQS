pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property string profile: "balanced" // "power-saver" | "balanced" | "performance"
    property var profiles: ["power-saver", "balanced", "performance"]

    readonly property string iconName: {
        if (profile === "power-saver") return "eco"
        if (profile === "performance") return "rocket_launch"
        return "balance"
    }

    function setProfile(nextProfile) {
        if (!available) return
        root.profile = nextProfile
        setProc.command = ["powerprofilesctl", "set", nextProfile]
        setProc.running = true
    }

    function cycleProfile() {
        const idx = profiles.indexOf(profile)
        const next = profiles[(idx + 1) % profiles.length]
        setProfile(next)
    }

    Process {
        id: detectProc
        command: ["sh", "-c", "command -v powerprofilesctl >/dev/null 2>&1 && powerprofilesctl get"]
        stdout: SplitParser {
            onRead: line => {
                const val = line.trim()
                if (val === "power-saver" || val === "balanced" || val === "performance") {
                    root.available = true
                    root.profile = val
                }
            }
        }
        onExited: code => {
            if (code !== 0) root.available = false
        }
    }

    Process {
        id: setProc
        onExited: refreshTimer.restart()
    }

    Timer {
        id: refreshTimer
        interval: 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: detectProc.running = true
    }
}

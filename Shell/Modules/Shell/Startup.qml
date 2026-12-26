import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.Components

Scope {
    id: root

    readonly property string homeDir: Quickshell.env("HOME") || ""
    readonly property string wallpaperPath: homeDir + "/Pictures/Wallpapers/.current_wallpaper"
    readonly property string audioPath: homeDir + "/.config/quickshell/Assets/Audio/startup.ogg"
    readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || "/run/user/1000"
    readonly property string waylandDisplay: Quickshell.env("WAYLAND_DISPLAY") || "wayland-1"
    readonly property string awwwSocket: runtimeDir + "/" + waylandDisplay + "-awww-daemon.sock"

    property bool runningCeremony: false
    property bool shellUiVisible: true
    property real scrimOpacity: 0.0
    property real revealProgress: 0.0
    property string mode: "boot"

    readonly property string userName: {
        const u = Quickshell.env("USER") || "User";
        return u.charAt(0).toUpperCase() + u.slice(1);
    }

    function startCeremony(targetMode) {
        // Clear stale state first so late process callbacks become no-ops.
        root.runningCeremony = false
        ceremonySafetyTimer.stop()
        wallpaperDelayTimer.stop()
        audioDelayTimer.stop()
        settleDelayTimer.stop()
        revealAnim.stop()
        fadeOutAnim.stop()
        wallpaperAndMatugen.running = false
        startupSound.running = false

        root.mode = targetMode || "boot"
        // Beat 1: blur overlay + greeting reveal, with the startup audio starting
        // immediately after a tiny audio-ready settle.
        root.runningCeremony = true
        root.shellUiVisible = false
        root.scrimOpacity = 1.0
        root.revealProgress = 0.0

        ceremonySafetyTimer.restart()
        revealAnim.restart()
        audioDelayTimer.restart()

        // Beat 2: wallpaper + Matugen wait until the welcome reveal has settled.
        wallpaperDelayTimer.restart()
    }

    function finishCeremony() {
        if (!root.runningCeremony || fadeOutAnim.running)
            return
        // Beat 3 end: fade the overlay after wallpaper/Matugen have finished.
        fadeOutAnim.restart()
    }

    function resetCeremony() {
        // Clear the active flag first so late process callbacks become no-ops.
        root.runningCeremony = false
        ceremonySafetyTimer.stop()
        wallpaperDelayTimer.stop()
        audioDelayTimer.stop()
        settleDelayTimer.stop()
        revealAnim.stop()
        fadeOutAnim.stop()
        wallpaperAndMatugen.running = false
        startupSound.running = false
        root.scrimOpacity = 0.0
        root.revealProgress = 0.0
        root.shellUiVisible = true
    }

    IpcHandler {
        target: "startup"

        function run() {
            root.startCeremony("boot")
        }

        function reset() {
            root.resetCeremony()
        }

        function trigger(modeName: string) {
            root.startCeremony(modeName || "manual")
        }

        function isDone(): string {
            return root.runningCeremony ? "0" : "1"
        }
    }

    // Beat 2: awww image (stale-socket recovery, at most one daemon restart) + matugen.
    Process {
        id: wallpaperAndMatugen
        command: [
            "sh", "-c",
            'wp="$1"; sock="$2"; ' +
            'restart_awww() { ' +
            '  pkill -x awww-daemon 2>/dev/null || true; ' +
            '  i=0; while [ "$i" -lt 20 ] && pgrep -x awww-daemon >/dev/null 2>&1; do sleep 0.1; i=$((i+1)); done; ' +
            '  pkill -9 -x awww-daemon 2>/dev/null || true; ' +
            '  rm -f "$sock"; ' +
            '  setsid -f awww-daemon >/tmp/awwwd.log 2>&1 || (awww-daemon >/tmp/awwwd.log 2>&1 &); ' +
            '  i=0; while [ "$i" -lt 30 ]; do awww query >/dev/null 2>&1 && break; sleep 0.1; i=$((i+1)); done; ' +
            '}; ' +
            'if [ -e "$wp" ] && command -v awww >/dev/null 2>&1; then ' +
            '  if ! awww img "$wp" --transition-type center --transition-duration 1.5 --transition-fps 60 >/tmp/awww-img.log 2>&1; then ' +
            '    restart_awww; ' +
            '    awww img "$wp" --transition-type center --transition-duration 1.5 --transition-fps 60 >>/tmp/awww-img.log 2>&1 || true; ' +
            '  fi; ' +
            'fi; ' +
            'if [ -e "$wp" ] && command -v matugen >/dev/null 2>&1; then ' +
            '  real_wp=$(readlink -f "$wp" 2>/dev/null || printf "%s" "$wp"); ' +
            '  matugen image "$real_wp" -m dark --source-color-index 0 >/tmp/matugen.log 2>&1 || true; ' +
            'fi',
            "_",
            root.wallpaperPath,
            root.awwwSocket
        ]
        onExited: {
            // Failures/non-zero exits are non-fatal; let the UI settle, then fade.
            if (!root.runningCeremony || fadeOutAnim.running)
                return
            settleDelayTimer.restart()
        }
    }

    // Beat 1 audio: startup sound via pw-play, gated only by a tiny settle.
    Process {
        id: startupSound
        command: [
            "sh", "-c",
            'aud="$1"; if [ -f "$aud" ] && command -v pw-play >/dev/null 2>&1; then pw-play "$aud" >/dev/null 2>&1 || true; fi',
            "_",
            root.audioPath
        ]
    }

    // Never allow the overlay to stay stuck if any beat hangs.
    Timer {
        id: ceremonySafetyTimer
        interval: 15000
        repeat: false
        onTriggered: root.resetCeremony()
    }

    // Beat 1 audio starts right away after a tiny audio-sink settle.
    Timer {
        id: audioDelayTimer
        interval: 200
        repeat: false
        onTriggered: {
            if (!root.runningCeremony)
                return
            startupSound.running = true
        }
    }

    // Beat 2 starts after Beat 1's 1800ms reveal has settled.
    Timer {
        id: wallpaperDelayTimer
        interval: 1900
        repeat: false
        onTriggered: {
            if (!root.runningCeremony)
                return
            wallpaperAndMatugen.running = true
        }
    }

    // Small post-wallpaper settle before lifting the overlay.
    Timer {
        id: settleDelayTimer
        interval: 300
        repeat: false
        onTriggered: {
            if (!root.runningCeremony)
                return
            root.finishCeremony()
        }
    }

    // Beat 1: reveals the greeting from left to right.
    NumberAnimation {
        id: revealAnim
        target: root
        property: "revealProgress"
        from: 0.0
        to: 1.0
        duration: 1800
        easing.type: Easing.InOutCubic
    }

    // Beat 4: fades out the overlay over 600ms.
    NumberAnimation {
        id: fadeOutAnim
        target: root
        property: "scrimOpacity"
        from: 1.0
        to: 0.0
        duration: 600
        easing.type: Easing.OutCubic
        onFinished: {
            ceremonySafetyTimer.stop()
            wallpaperDelayTimer.stop()
            audioDelayTimer.stop()
            settleDelayTimer.stop()
            revealAnim.stop()
            wallpaperAndMatugen.running = false
            startupSound.running = false
            root.scrimOpacity = 0.0
            root.revealProgress = 0.0
            root.runningCeremony = false
            root.shellUiVisible = true
        }
    }

    PanelWindow {
        id: overlayWindow
        visible: root.runningCeremony || root.scrimOpacity > 0.001
        exclusionMode: ExclusionMode.Ignore
        aboveWindows: true
        color: "transparent"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Rectangle {
            id: darkBackdrop
            anchors.fill: parent
            color: "#090b0e"
            // Keep the wallpaper transition visible through the overlay.
            opacity: root.scrimOpacity * 0.15
        }

        Rectangle {
            id: blurScrim
            anchors.fill: parent
            color: Colors.surface_container_lowest
            // Translucent scrim: dims/blurs the wallpaper without hiding Beat 2.
            opacity: root.scrimOpacity * 0.35
            layer.enabled: true
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: 0.85
                blurMax: 32
            }
        }

        Item {
            id: welcomeReveal
            anchors.centerIn: parent
            width: welcomeText.implicitWidth
            height: welcomeText.implicitHeight
            opacity: root.scrimOpacity

            Item {
                id: revealClip
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                clip: true
                width: welcomeText.implicitWidth * root.revealProgress

                Text {
                    id: welcomeText
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Welcome back, " + root.userName
                    color: Colors.on_surface
                    font.family: "Google Sans Flex"
                    font.pixelSize: 42
                    font.weight: Font.Medium
                }
            }
        }
    }
}

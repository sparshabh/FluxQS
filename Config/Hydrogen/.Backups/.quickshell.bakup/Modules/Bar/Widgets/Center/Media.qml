import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Components.Animations
import qs.Components.Containers
import qs.Components.Controls
import qs.Components.Icons
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

Pill {
    id: mediaRoot

    readonly property int barCount: Math.max(8, Variables.mediaSampleCount)
    property var targetBins: []
    property var smoothBins: []

    readonly property var player: {
        const players = Mpris.players?.values ?? []
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && p.playbackState === MprisPlaybackState.Playing)
                return p
        }
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && (p.trackTitle || p.identity))
                return p
        }
        return players.length > 0 ? players[0] : null
    }

    readonly property bool isPlaying: player?.playbackState === MprisPlaybackState.Playing
    readonly property bool hasMedia: player !== null && Boolean(player.trackTitle || player.trackArtist || player.identity)
    readonly property string artUrl: player?.trackArtUrl ?? ""

    function initBins() {
        const t = []
        const s = []
        for (let i = 0; i < barCount; i++) {
            t.push(0)
            s.push(0)
        }
        targetBins = t
        smoothBins = s
    }

    function parseCavaLine(line) {
        const parts = line.trim().split(";")
        const next = []
        for (let i = 0; i < parts.length; i++) {
            const token = parts[i].trim()
            if (token.length === 0) continue
            const val = Number(token)
            if (!isNaN(val)) {
                const norm = val > 1.0 ? Math.min(1.0, val / 100.0) : Math.min(1.0, Math.max(0.0, val))
                next.push(norm)
            }
        }
        if (next.length === 0) return

        const bandCount = 5
        const bands = []
        for (let b = 0; b < bandCount; b++) {
            const start = Math.floor((b / bandCount) * next.length)
            const end = Math.max(start + 1, Math.floor(((b + 1) / bandCount) * next.length))
            let sum = 0
            let n = 0
            for (let k = start; k < end && k < next.length; k++) {
                sum += next[k]
                n++
            }
            bands.push(n > 0 ? sum / n : 0)
        }

        const resampled = []
        for (let i = 0; i < barCount; i++) {
            const pos = (i / Math.max(1, barCount - 1)) * (bands.length - 1)
            const idx = Math.floor(pos)
            const frac = pos - idx
            const a = bands[Math.min(bands.length - 1, idx)] ?? 0
            const b = bands[Math.min(bands.length - 1, idx + 1)] ?? a
            const smoothFrac = (1 - Math.cos(frac * Math.PI)) * 0.5
            resampled.push(a + (b - a) * smoothFrac)
        }
        targetBins = resampled
    }

    Component.onCompleted: initBins()

    visible: hasMedia
    padding: Variables.pillPadding
    radius: Variables.pillRadius
    color: Colors.surface_container_lowest
    border.width: 0
    clip: true
    implicitHeight: parent?.height ?? Variables.exclusiveZone
    implicitWidth: visible ? Variables.mediaActiveWidth : 0

    Behavior on color { CAnim {} }
    Behavior on implicitWidth {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    Process {
        id: cavaProc
        running: mediaRoot.visible && mediaRoot.isPlaying
        command: [
            "sh", "-c",
            "cava -p /dev/stdin << 'EOF'\n" +
            "[general]\n" +
            "framerate = 60\n" +
            "bars = " + mediaRoot.barCount + "\n" +
            "[smoothing]\n" +
            "integral = 75\n" +
            "monstercat = 1\n" +
            "[output]\n" +
            "method = raw\n" +
            "raw_target = /dev/stdout\n" +
            "data_format = ascii\n" +
            "ascii_max_range = 100\n" +
            "bar_delimiter = 59\n" +
            "frame_delimiter = 10\n" +
            "EOF"
        ]

        stdout: SplitParser {
            onRead: line => mediaRoot.parseCavaLine(line)
        }
    }

    FrameAnimation {
        running: mediaRoot.visible && (mediaRoot.isPlaying || hasActiveEnergy())

        function hasActiveEnergy() {
            for (let i = 0; i < mediaRoot.smoothBins.length; i++) {
                if ((mediaRoot.smoothBins[i] ?? 0) > 0.005) return true
            }
            return false
        }

        onTriggered: {
            const nextSmooth = []
            let changed = false
            for (let i = 0; i < mediaRoot.barCount; i++) {
                const cur = mediaRoot.smoothBins[i] ?? 0
                const goal = mediaRoot.isPlaying ? (mediaRoot.targetBins[i] ?? 0) : 0
                const rate = goal > cur ? 0.26 : 0.12
                const updated = cur + (goal - cur) * rate
                const clean = updated < 0.003 ? 0 : updated
                if (Math.abs(clean - cur) > 0.0005) changed = true
                nextSmooth.push(clean)
            }
            if (changed) {
                mediaRoot.smoothBins = nextSmooth
                visualizerCanvas.requestPaint()
            }
        }
    }

    // Pill-shaped mask so the visualizer conforms to the literal outer bottom edge & corners
    Rectangle {
        id: pillVisualizerMask
        x: -mediaRoot.padding
        y: -mediaRoot.padding
        width: mediaRoot.width
        height: mediaRoot.height
        radius: mediaRoot.radius
        color: "white"
        visible: false
        layer.enabled: true
    }

    Canvas {
        id: visualizerCanvas
        x: -mediaRoot.padding
        y: -mediaRoot.padding
        width: mediaRoot.width
        height: mediaRoot.height
        visible: false
        layer.enabled: true

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (width <= 0 || height <= 0) return

            const bins = mediaRoot.smoothBins
            const count = bins.length
            if (count < 2) return

            const baseY = height
            const maxCap = height * 0.90
            const restHeight = Math.max(2, height * 0.08)
            const maxWaveHeight = Math.max(4, maxCap - restHeight)

            ctx.beginPath()
            ctx.moveTo(0, baseY)

            const pts = []
            for (let i = 0; i < count; i++) {
                const u = i / (count - 1)
                const x = u * width
                const amp = Math.min(1.0, Math.max(0.0, bins[i] ?? 0))
                const centerWeight = 0.72 + 0.28 * Math.sin(u * Math.PI)
                const h = restHeight + amp * maxWaveHeight * centerWeight
                pts.push({ x: x, y: baseY - Math.min(maxCap, h) })
            }

            ctx.lineTo(pts[0].x, pts[0].y)
            for (let i = 1; i < pts.length - 1; i++) {
                const midX = (pts[i].x + pts[i + 1].x) * 0.5
                const midY = (pts[i].y + pts[i + 1].y) * 0.5
                ctx.quadraticCurveTo(pts[i].x, pts[i].y, midX, midY)
            }
            const last = pts[pts.length - 1]
            ctx.lineTo(last.x, last.y)
            ctx.lineTo(width, baseY)
            ctx.closePath()

            ctx.fillStyle = Qt.rgba(
                Qt.color(Colors.primary).r,
                Qt.color(Colors.primary).g,
                Qt.color(Colors.primary).b,
                0.22
            )
            ctx.fill()
        }
    }

    MultiEffect {
        x: -mediaRoot.padding
        y: -mediaRoot.padding
        width: mediaRoot.width
        height: mediaRoot.height
        source: visualizerCanvas
        maskEnabled: true
        maskSource: pillVisualizerMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.25
        visible: visualizerCanvas.width > 0 && visualizerCanvas.height > 0
    }

    Row {
        id: mainRow
        anchors.fill: parent
        anchors.leftMargin: Positions.mediaArtLeftMargin + Positions.mediaInnerPadding
        anchors.rightMargin: Positions.mediaControlsRightMargin
        spacing: Positions.mediaInnerPadding + 4

        // Circular album cover
        Item {
            id: artContainer
            width: Variables.mediaArtSize
            height: Variables.mediaArtSize
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: circleMaskSource
                anchors.fill: parent
                radius: width / 2
                color: "white"
                visible: false
                layer.enabled: true
            }

            Rectangle {
                id: artFallbackCircle
                anchors.fill: parent
                radius: width / 2
                color: Colors.surface_container_highest
                visible: !coverArtMasked.visible

                Icon {
                    anchors.centerIn: parent
                    name: "music_note"
                    size: Variables.mediaArtIconSize
                    color: Colors.on_surface_variant
                }
            }

            Image {
                id: rawArtImage
                anchors.fill: parent
                source: mediaRoot.artUrl
                sourceSize: Qt.size(Variables.mediaArtSize * 2, Variables.mediaArtSize * 2)
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                id: coverArtMasked
                anchors.fill: parent
                source: rawArtImage
                maskEnabled: true
                maskSource: circleMaskSource
                maskThresholdMin: 0.5
                maskSpreadAtMin: 0.25
                visible: rawArtImage.status === Image.Ready && mediaRoot.artUrl.length > 0
            }
        }

        // Spacer pushing transport controls cleanly to the right
        Item {
            width: Math.max(0, parent.width - artContainer.width - controlsRow.width - parent.spacing * 2)
            height: 1
        }

        // Transport controls: Previous, Play/Pause, Next
        Row {
            id: controlsRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Positions.mediaControlsSpacing

            Item {
                width: Variables.mediaSideButtonSize
                height: Variables.mediaSideButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaSideButtonRadius
                    color: prevArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: "skip_previous"
                    size: Variables.mediaControlIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.previous()
                }
            }

            Item {
                width: Variables.mediaPlayButtonSize
                height: Variables.mediaPlayButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaPlayButtonRadius
                    color: playArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: mediaRoot.isPlaying ? "pause" : "play_arrow"
                    size: Variables.mediaPlayIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.togglePlaying()
                }
            }

            Item {
                width: Variables.mediaSideButtonSize
                height: Variables.mediaSideButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaSideButtonRadius
                    color: nextArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: "skip_next"
                    size: Variables.mediaControlIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.next()
                }
            }
        }
    }
}


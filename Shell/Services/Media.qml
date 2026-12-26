pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.Settings.User as UserSettings

Singleton {
    id: media

    property int pollTick: 0
    property var preferredPlayer: null
    property var sinkStreams: []
    property real positionSec: 0
    property real lengthSec: 0

    readonly property var players: []

    readonly property var activeSinkStream: {
        void(media.pollTick)
        const streams = media.sinkStreams
        if (!streams || !streams.length)
            return null

        if (preferredPlayer !== null && preferredPlayer !== undefined) {
            for (let i = 0; i < streams.length; i++) {
                if (streams[i] && (streams[i].index === preferredPlayer || streams[i].appName === preferredPlayer))
                    return streams[i]
            }
        }

        // Prefer active (non-corked, non-muted) streams first, then any non-corked stream, then first stream
        for (let i = 0; i < streams.length; i++) {
            if (streams[i] && !streams[i].corked && !streams[i].muted)
                return streams[i]
        }
        for (let i = 0; i < streams.length; i++) {
            if (streams[i] && !streams[i].corked)
                return streams[i]
        }
        return streams[0] || null
    }

    // Kept for compatibility with existing bindings without exposing MPRIS
    readonly property var activePlayer: null
    readonly property bool hasMprisPlayer: false
    readonly property bool hasSinkStream: activeSinkStream !== null && activeSinkStream !== undefined
    readonly property bool hasPlayer: hasSinkStream

    readonly property string playerName: {
        const s = media.activeSinkStream
        if (!s) return ""
        return String(s.appName || s.binaryName || ("Stream #" + s.index))
    }

    readonly property string title: {
        const s = media.activeSinkStream
        if (!s) return ""
        return String(s.mediaName || s.appName || "Playing Audio")
    }

    readonly property string artist: {
        const s = media.activeSinkStream
        if (!s) return ""
        return String(s.appName || "")
    }

    readonly property string album: ""
    readonly property string artUrl: ""

    readonly property bool isPlaying: {
        void(media.pollTick)
        const s = media.activeSinkStream
        if (!s) return false
        return s.state === "RUNNING" || (!s.corked && !s.muted)
    }

    readonly property bool canPlay: false
    readonly property bool canPause: false
    readonly property bool canGoNext: false
    readonly property bool canGoPrevious: false
    readonly property bool canSeek: false

    function _parseSinkInputs(rawText) {
        const parsed = []
        if (!rawText || typeof rawText !== "string" || rawText.trim().length === 0)
            return parsed

        const blocks = rawText.split(/\n(?=Sink Input #)/)
        for (let b = 0; b < blocks.length; b++) {
            const block = blocks[b]
            const idxMatch = block.match(/^Sink Input #(\d+)/)
            if (!idxMatch) continue

            const props = {}
            const propRegex = /^\s*([a-zA-Z0-9._-]+)\s*=\s*"(.*)"\s*$/gm
            let m
            while ((m = propRegex.exec(block)) !== null) {
                props[m[1]] = m[2]
            }

            const stateMatch = block.match(/^\s*State:\s*(\S+)/m)
            const state = stateMatch ? stateMatch[1].toUpperCase() : "RUNNING"
            const muteMatch = block.match(/^\s*Mute:\s*(yes|no)/im)
            const muted = muteMatch ? (muteMatch[1].toLowerCase() === "yes") : false

            const appName = props["application.name"] || props["media.name"] || ("Stream #" + idxMatch[1])
            const binaryName = props["application.process.binary"] || ""
            const mediaName = props["media.name"] || props["application.name"] || appName

            parsed.push({
                index: Number(idxMatch[1]),
                state: state,
                muted: muted,
                corked: state === "CORKED",
                appName: appName,
                binaryName: binaryName,
                mediaName: mediaName
            })
        }
        return parsed
    }

    function refreshSinks() {
        if (!sinkProc.running)
            sinkProc.running = true
    }

    onActiveSinkStreamChanged: {
        media.positionSec = 0
        media.lengthSec = 0
    }

    Process {
        id: sinkProc
        command: ["pactl", "list", "sink-inputs"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                media.sinkStreams = media._parseSinkInputs(this.text || "")
                media.pollTick = (media.pollTick + 1) % 1000000
            }
        }
    }

    Process {
        id: sinkWatcher
        command: ["pactl", "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (typeof line === "string" && (line.indexOf("sink-input") !== -1 || line.indexOf("sink") !== -1)) {
                    media.refreshSinks()
                }
            }
        }
    }

    Timer {
        interval: Math.max(250, Number(UserSettings.Media.positionInterval) || 1000)
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            media.pollTick = (media.pollTick + 1) % 1000000
            media.refreshSinks()
            if (media.hasSinkStream && media.isPlaying) {
                media.positionSec = media.positionSec + (interval / 1000.0)
            }
        }
    }

    function playPause() {}
    function next() {}
    function previous() {}
    function seek(_seconds) {}
}

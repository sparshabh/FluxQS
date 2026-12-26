pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Safe PipeWire audio service wrapper guarding null sinks/sources and audio streams.
Singleton {
    id: root

    property var sink: null
    property var source: null
    property bool ready: false
    property bool muted: false
    property real volume: 0.0
    property int volumePercent: 0

    function clamp01(val) {
        const n = Number(val)
        if (isNaN(n) || !isFinite(n))
            return 0.0
        if (n < 0.0)
            return 0.0
        if (n > 1.0)
            return 1.0
        return n
    }

    function safeInt(val, fallback) {
        const n = Number(val)
        if (isNaN(n) || !isFinite(n))
            return fallback
        return Math.round(n)
    }

    function syncAudioState() {
        const pwReady = (typeof Pipewire !== "undefined" && Pipewire && Pipewire.ready === true)
        root.ready = pwReady

        const activeSink = (typeof Pipewire !== "undefined" && Pipewire && Pipewire.defaultAudioSink)
            ? Pipewire.defaultAudioSink
            : null
        const activeSource = (typeof Pipewire !== "undefined" && Pipewire && Pipewire.defaultAudioSource)
            ? Pipewire.defaultAudioSource
            : null

        root.sink = activeSink
        root.source = activeSource

        if (activeSink && activeSink.audio) {
            const rawVol = clamp01(activeSink.audio.volume)
            root.volume = rawVol
            root.volumePercent = safeInt(rawVol * 100, 0)
            root.muted = Boolean(activeSink.audio.muted)
        } else {
            root.volume = 0.0
            root.volumePercent = 0
            root.muted = false
        }
    }

    function setVolume(vol) {
        const target = root.sink || ((typeof Pipewire !== "undefined" && Pipewire) ? Pipewire.defaultAudioSink : null)
        if (!target || !target.audio)
            return
        const clamped = clamp01(vol)
        target.audio.volume = clamped
        root.volume = clamped
        root.volumePercent = safeInt(clamped * 100, 0)
    }

    function setVolumePercent(pct) {
        const n = Number(pct)
        if (isNaN(n) || !isFinite(n))
            return
        setVolume(n / 100.0)
    }

    function setMuted(muteState) {
        const target = root.sink || ((typeof Pipewire !== "undefined" && Pipewire) ? Pipewire.defaultAudioSink : null)
        if (!target || !target.audio)
            return
        const nextMuted = Boolean(muteState)
        target.audio.muted = nextMuted
        root.muted = nextMuted
    }

    function toggleMute() {
        const target = root.sink || ((typeof Pipewire !== "undefined" && Pipewire) ? Pipewire.defaultAudioSink : null)
        if (!target || !target.audio)
            return
        setMuted(!Boolean(target.audio.muted))
    }

    Component.onCompleted: syncAudioState()

    Connections {
        target: (typeof Pipewire !== "undefined") ? Pipewire : null
        ignoreUnknownSignals: true
        function onReadyChanged() { root.syncAudioState() }
        function onDefaultAudioSinkChanged() { root.syncAudioState() }
        function onDefaultAudioSourceChanged() { root.syncAudioState() }
    }

    Connections {
        target: (root.sink && root.sink.audio) ? root.sink.audio : null
        ignoreUnknownSignals: true
        function onVolumeChanged() { root.syncAudioState() }
        function onMutedChanged() { root.syncAudioState() }
    }

    Timer {
        id: audioPollTimer
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.syncAudioState()
    }
}

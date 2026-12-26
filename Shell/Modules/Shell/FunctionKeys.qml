import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.Services
import qs.Settings.User as UserSettings

// KL89 Fn-layer function keys (F1-F12), exposed through the `fnkeys` IPC target.
Scope {
    id: root

    readonly property real volumeStep: {
        const step = Number(UserSettings.Audio.volumeStep)
        return (isFinite(step) && step > 0) ? Math.min(1, step) : 0.05
    }

    readonly property real brightnessStep: {
        const step = Number(UserSettings.Display.brightnessStep)
        return (isFinite(step) && step > 0) ? Math.min(1, step) : 0.05
    }

    property bool hasWpctl: false
    property bool fullscreenQueryPending: false
    property bool desktopHidden: false
    property int hiddenWorkspaceId: -1
    property var hiddenAddresses: []

    function _execDetached(args) {
        if (!args || args.length === 0)
            return
        try {
            if (typeof Quickshell !== "undefined" && Quickshell
                && typeof Quickshell.execDetached === "function") {
                Quickshell.execDetached(args)
            }
        } catch (e) {}
    }

    function _runShell(script) {
        if (!script)
            return
        root._execDetached(["sh", "-c", "(" + script + ") >/dev/null 2>&1 || true"])
    }

    function _callOsd(method, args) {
        if (!method || typeof OSD === "undefined" || !OSD)
            return undefined
        if (typeof OSD[method] !== "function")
            return undefined
        try {
            return OSD[method].apply(OSD, args || [])
        } catch (e) {
            return undefined
        }
    }

    function _refreshHyprland() {
        try {
            if (typeof Hyprland !== "undefined" && Hyprland
                && typeof Hyprland.refreshToplevels === "function") {
                Hyprland.refreshToplevels()
            }
        } catch (e) {}
    }

    function _dispatch(request) {
        if (!request)
            return
        try {
            if (typeof Hyprland !== "undefined" && Hyprland
                && typeof Hyprland.dispatch === "function") {
                Hyprland.dispatch(request)
                root._refreshHyprland()
                return
            }
        } catch (e) {}
        root._execDetached([
            "sh", "-c",
            'command -v hyprctl >/dev/null 2>&1 && hyprctl dispatch "$1" >/dev/null 2>&1 || true',
            "_", request
        ])
    }

    function _usingLua() {
        try {
            return typeof Hyprland !== "undefined" && Hyprland
                && Hyprland.usingLua === true
        } catch (e) {}
        return false
    }

    function _normalizeAddress(address) {
        let value = address ? String(address).trim() : ""
        if (!value)
            return ""
        if (value.indexOf("0x") !== 0)
            value = "0x" + value
        return value
    }

    function _moveWindowToWorkspace(address, workspace, follow) {
        const addr = root._normalizeAddress(address)
        if (!addr || workspace === undefined || workspace === null)
            return

        if (root._usingLua()) {
            const wsExpr = (typeof workspace === "number")
                ? String(workspace)
                : JSON.stringify(String(workspace))
            root._dispatch(
                "hl.dsp.window.move({ window = "
                + JSON.stringify("address:" + addr)
                + ", workspace = " + wsExpr
                + ", follow = " + (follow === true ? "true" : "false") + " })"
            )
            return
        }

        const op = follow === true ? "movetoworkspace" : "movetoworkspacesilent"
        root._dispatch(op + " " + String(workspace) + ",address:" + addr)
    }

    // Fn + F1: launch the media player when available.
    function mediaPlayer() {
        root._execDetached([
            "sh", "-c",
            'if command -v spotify >/dev/null 2>&1; then ' +
            '  if command -v setsid >/dev/null 2>&1; then setsid -f spotify >/dev/null 2>&1; else spotify >/dev/null 2>&1 & fi; ' +
            'elif command -v rhythmbox >/dev/null 2>&1; then ' +
            '  if command -v setsid >/dev/null 2>&1; then setsid -f rhythmbox >/dev/null 2>&1; else rhythmbox >/dev/null 2>&1 & fi; ' +
            'elif command -v xdg-open >/dev/null 2>&1 && [ -d "$HOME/Music" ]; then ' +
            '  xdg-open "$HOME/Music" >/dev/null 2>&1 & ' +
            'fi'
        ])
    }

    function _adjustVolume(delta) {
        const step = Math.abs(Number(delta))
        if (!isFinite(step) || step <= 0 || !root.hasWpctl)
            return

        if (typeof OSD !== "undefined" && OSD && typeof OSD.setVolume === "function") {
            const current = Number(OSD.volume)
            const base = (isFinite(current) && current >= 0) ? current : 0
            const next = Math.max(0, Math.min(1, base + delta))
            root._callOsd("setVolume", [next])
            return
        }

        const pct = Math.max(1, Math.round(step * 100))
        const op = delta >= 0 ? "+" : "-"
        root._runShell('command -v wpctl >/dev/null 2>&1 || exit 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ ' + pct + '%' + op)
    }

    function volumeDown() {
        root._adjustVolume(-root.volumeStep)
    }

    function volumeUp() {
        root._adjustVolume(root.volumeStep)
    }

    function toggleMute() {
        if (!root.hasWpctl)
            return

        if (typeof OSD !== "undefined" && OSD && typeof OSD.toggleMute === "function") {
            root._callOsd("toggleMute", [])
            return
        }

        root._runShell('command -v wpctl >/dev/null 2>&1 || exit 0; wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle')
    }

    function _playerctl(action) {
        if (!action)
            return
        root._execDetached([
            "sh", "-c",
            'command -v playerctl >/dev/null 2>&1 || exit 0; playerctl "$1" >/dev/null 2>&1 || true',
            "_", action
        ])
    }

    function _currentBrightness() {
        try {
            if (typeof OSD !== "undefined" && OSD) {
                const current = Number(OSD.brightness)
                if (isFinite(current) && current >= 0)
                    return Math.min(1, current)
            }
        } catch (e) {}
        return 0
    }

    function _adjustBrightness(delta) {
        const step = Math.abs(Number(delta))
        if (!isFinite(step) || step <= 0)
            return

        if (typeof OSD !== "undefined" && OSD && typeof OSD.setBrightness === "function") {
            const base = root._currentBrightness()
            const next = Math.max(0, Math.min(1, base + delta))
            root._callOsd("setBrightness", [next])
            return
        }

        const pct = Math.max(1, Math.round(step * 100))
        const op = delta >= 0 ? "+" : "-"
        root._runShell('if [ -z "$(ls -A /sys/class/backlight 2>/dev/null)" ] && command -v ddcutil >/dev/null 2>&1; then cur=$(ddcutil --bus 12 -t getvcp 10 2>/dev/null | awk "{print \$4}"); cur=${cur:-50}; step=5; if [ "' + op + '" = "+" ]; then next=$((cur + step)); else next=$((cur - step)); fi; [ "$next" -lt 0 ] && next=0; [ "$next" -gt 100 ] && next=100; ddcutil --bus 12 --noverify --sleep-multiplier 0.2 setvcp 10 "$next" >/dev/null 2>&1 || true; elif command -v brightnessctl >/dev/null 2>&1; then brightnessctl -c backlight -q set ' + pct + '%' + op + ' >/dev/null 2>&1 || true; fi')
    }

    function brightnessDown() {
        root._adjustBrightness(-root.brightnessStep)
    }

    function brightnessUp() {
        root._adjustBrightness(root.brightnessStep)
    }

    function stop() { root._playerctl("stop") }
    function previous() { root._playerctl("previous") }
    function playPause() { root._playerctl("play-pause") }
    function next() { root.noop() }

    function _workspaceIdOf(toplevel) {
        if (!toplevel)
            return -1
        try {
            if (toplevel.workspace && toplevel.workspace.id !== undefined && toplevel.workspace.id !== null)
                return Number(toplevel.workspace.id)
            const ipc = toplevel.lastIpcObject || {}
            if (ipc.workspace && ipc.workspace.id !== undefined && ipc.workspace.id !== null)
                return Number(ipc.workspace.id)
        } catch (e) {}
        return -1
    }

    function _addressOf(toplevel) {
        if (!toplevel)
            return ""
        try {
            const ipc = toplevel.lastIpcObject || {}
            const addr = toplevel.address || ipc.address || ""
            return addr ? String(addr) : ""
        } catch (e) {}
        return ""
    }

    function _activeToplevel() {
        try {
            if (typeof Hyprland === "undefined" || !Hyprland || !Hyprland.toplevels)
                return null

            const workspaceId = root._activeWorkspaceId()
            if (!(workspaceId > 0))
                return null

            const values = Hyprland.toplevels.values || []
            const candidates = []
            for (let i = 0; i < values.length; i++) {
                const tl = values[i]
                if (!tl)
                    continue
                const ipc = tl.lastIpcObject || {}
                if (ipc.mapped === false || ipc.hidden === true || ipc.visible === false)
                    continue
                if (root._workspaceIdOf(tl) !== workspaceId)
                    continue
                candidates.push(tl)
            }
            if (!candidates.length)
                return null

            const active = Hyprland.activeToplevel
            if (active) {
                const activeAddress = root._addressOf(active)
                for (let i = 0; i < candidates.length; i++) {
                    if (root._addressOf(candidates[i]) === activeAddress)
                        return candidates[i]
                }
            }

            for (let i = 0; i < candidates.length; i++) {
                const ipc = candidates[i].lastIpcObject || {}
                if (ipc.focusHistoryID === 0)
                    return candidates[i]
            }

            for (let i = 0; i < candidates.length; i++) {
                if (candidates[i].activated === true)
                    return candidates[i]
            }

            if (candidates.length === 1)
                return candidates[0]
        } catch (e) {}
        return null
    }

    function _activeWorkspaceId() {
        try {
            if (typeof Hyprland !== "undefined" && Hyprland
                && Hyprland.focusedWorkspace
                && Hyprland.focusedWorkspace.id !== undefined) {
                return Number(Hyprland.focusedWorkspace.id)
            }
            const active = root._activeToplevel()
            if (active)
                return root._workspaceIdOf(active)
        } catch (e) {}
        return -1
    }

    function _workspaceToplevels(workspaceId) {
        const addresses = []
        try {
            if (typeof Hyprland === "undefined" || !Hyprland || !Hyprland.toplevels)
                return addresses
            const values = Hyprland.toplevels.values || []
            for (let i = 0; i < values.length; i++) {
                const tl = values[i]
                if (!tl)
                    continue
                const ipc = tl.lastIpcObject || {}
                if (ipc.mapped === false || ipc.hidden === true)
                    continue
                if (root._workspaceIdOf(tl) !== workspaceId)
                    continue
                const addr = root._addressOf(tl)
                if (addr)
                    addresses.push(addr)
            }
        } catch (e) {}
        return addresses
    }

    function restoreDesktop() {
        const workspaceId = root.hiddenWorkspaceId
        const addresses = root.hiddenAddresses || []
        root.desktopHidden = false
        root.hiddenWorkspaceId = -1
        root.hiddenAddresses = []
        if (!(workspaceId > 0))
            return
        for (let i = 0; i < addresses.length; i++) {
            const addr = addresses[i]
            if (!addr)
                continue
            root._moveWindowToWorkspace(addr, workspaceId, false)
        }
    }

    // Fn + F9: hide all windows on the active workspace, or restore them.
    function toggleShowDesktop() {
        if (root.desktopHidden) {
            root.restoreDesktop()
            return
        }

        const workspaceId = root._activeWorkspaceId()
        if (!(workspaceId > 0))
            return
        const addresses = root._workspaceToplevels(workspaceId)
        if (!addresses.length)
            return

        root.hiddenWorkspaceId = workspaceId
        root.hiddenAddresses = addresses
        root.desktopHidden = true
        for (let i = 0; i < addresses.length; i++) {
            root._moveWindowToWorkspace(addresses[i], "special:showdesktop", false)
        }
    }

    function _activeWindowIsTiled() {
        const tl = root._activeToplevel()
        if (!tl)
            return false

        const ipc = tl.lastIpcObject
        if (!ipc || typeof ipc !== "object")
            return false

        const floating = ipc.floating === true || ipc.floating === 1 || ipc.floating === "true"
        if (floating)
            return false
        if (ipc.mapped === false || ipc.hidden === true || ipc.visible === false)
            return false
        if (ipc.isPopup === true || ipc.popup === true)
            return false
        if (ipc.pinned === true)
            return false

        const rawKind = (ipc.type !== undefined && ipc.type !== null) ? ipc.type : ipc.windowType
        const kind = rawKind ? String(rawKind).toLowerCase() : ""
        if (kind && kind !== "normal" && kind !== "toplevel" && kind !== "window")
            return false

        if (tl.activated !== true && ipc.focusHistoryID !== 0)
            return false

        // Special/scratchpad workspaces are not normal tiled application windows.
        if (!(root._workspaceIdOf(tl) > 0))
            return false

        return true
    }

    function _toggleFullscreenInfo(info) {
        if (!info || typeof info !== "object" || Array.isArray(info))
            return
        if (info.mapped === false || info.hidden === true || info.visible === false)
            return
        if (info.floating === true || info.pinned === true)
            return
        if (info.isPopup === true || info.popup === true)
            return

        const rawKind = (info.type !== undefined && info.type !== null) ? info.type : info.windowType
        const kind = rawKind ? String(rawKind).toLowerCase() : ""
        if (kind && kind !== "normal" && kind !== "toplevel" && kind !== "window")
            return

        const ws = info.workspace || {}
        if (!(Number(ws.id) > 0))
            return

        const address = root._normalizeAddress(info.address || "")
        if (!address)
            return

        if (root._usingLua()) {
            root._dispatch(
                'hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle", window = '
                + JSON.stringify("address:" + address) + " })"
            )
            return
        }

        root._dispatch("fullscreen 0")
    }

    // Fn + F11: toggle fullscreen only for a tiled, normal active application.
    // Query Hyprland's live active-window state so floating windows and popups
    // (which may not be reflected in cached Quickshell metadata) are skipped.
    function toggleFullscreen() {
        if (root.fullscreenQueryPending)
            return
        root.fullscreenQueryPending = true
        activeWindowQuery.running = true
    }

    // Fn + F8, Fn + F10 and Fn + F12 are explicit no-ops.
    function noop() {}

    function status(): string {
        let active = null
        try {
            const tl = root._activeToplevel()
            if (tl) {
                active = {
                    address: root._addressOf(tl),
                    workspace: root._workspaceIdOf(tl),
                    activated: tl.activated === true,
                    floating: Boolean((tl.lastIpcObject || {}).floating),
                    fullscreen: (tl.lastIpcObject || {}).fullscreen || 0
                }
            }
        } catch (e) {}
        return JSON.stringify({
            usingLua: root._usingLua(),
            hasWpctl: root.hasWpctl,
            brightness: root._currentBrightness(),
            brightnessStep: root.brightnessStep,
            desktopHidden: root.desktopHidden,
            hiddenWorkspaceId: root.hiddenWorkspaceId,
            hiddenCount: (root.hiddenAddresses || []).length,
            tiledActive: root._activeWindowIsTiled(),
            active: active
        })
    }

    IpcHandler {
        target: "fnkeys"

        function f1(): void { root.mediaPlayer() }
        function f2(): void { root.volumeDown() }
        function f3(): void { root.volumeUp() }
        function f4(): void { root.toggleMute() }
        function f5(): void { root.brightnessDown() }
        function f6(): void { root.brightnessUp() }
        function f7(): void { root.playPause() }
        function f8(): void { root.noop() }
        function f9(): void { root.toggleShowDesktop() }
        function f10(): void { root.noop() }
        function f11(): void { root.toggleFullscreen() }
        function f12(): void { root.noop() }

        function mediaPlayer(): void { root.mediaPlayer() }
        function volumeDown(): void { root.volumeDown() }
        function volumeUp(): void { root.volumeUp() }
        function mute(): void { root.toggleMute() }
        function stop(): void { root.stop() }
        function previous(): void { root.previous() }
        function brightnessDown(): void { root.brightnessDown() }
        function brightnessUp(): void { root.brightnessUp() }
        function playPause(): void { root.playPause() }
        function next(): void { root.noop() }
        function showDesktop(): void { root.toggleShowDesktop() }
        function fullscreen(): void { root.toggleFullscreen() }
        function status(): string { return root.status() }
    }

    Process {
        id: activeWindowQuery
        command: ["hyprctl", "activewindow", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.fullscreenQueryPending = false
                const text = (this.text || "").trim()
                if (!text)
                    return
                let info = null
                try {
                    info = JSON.parse(text)
                } catch (e) {
                    return
                }
                root._toggleFullscreenInfo(info)
            }
        }
        onExited: (code, status) => {
            root.fullscreenQueryPending = false
        }
    }

    Process {
        id: wpctlProbe
        command: ["sh", "-c", "command -v wpctl >/dev/null 2>&1"]
        running: true
        onExited: (code, status) => {
            root.hasWpctl = (code === 0)
        }
    }
}

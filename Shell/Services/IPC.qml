pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var launcher: null
    property real launcherAnchorX: -1
    property real launcherAnchorY: -1

    function _call(obj, fn, ...args) {
        if (obj && typeof obj[fn] === "function") {
            return obj[fn](...args)
        }
        return undefined
    }

    // 1. Desktop
    IpcHandler {
        target: "desktop"

        function toggleOverview(): void { root._call(Desktop, "toggleOverview") }
        function lock(): void { root._call(Desktop, "lock") }
        function powerMenu(): void { root._call(Desktop, "togglePowerMenu") }
    }

    // 2. Bar
    IpcHandler {
        target: "bar"

        function toggle(): void { root._call(Bar, "toggle") }
        function workspace(index: int): void { root._call(Bar, "switchWorkspace", index) }
        function toggleTray(): void { root._call(Bar, "toggleTray") }
        function toggleSearch(): void { root._call(Bar, "toggleSearch") }
    }

    // 3. Media
    IpcHandler {
        target: "media"

        function playPause(): void { root._call(Media, "playPause") }
        function next(): void { root._call(Media, "next") }
        function prev(): void { root._call(Media, "previous") }
        function show(): void { root._call(OSD, "showMedia") }
    }

    // 4. OSD
    IpcHandler {
        target: "osd"

        function volume(): void { root._call(OSD, "showVolume") }
        function brightness(): void { root._call(OSD, "showBrightness") }
        function mute(): void { root._call(OSD, "showMute") }
        function mic(): void { root._call(OSD, "showMic") }
        function show(kind: string, value: real): void { root._call(OSD, "trigger", kind, value) }
    }

    // 5. Notifications
    IpcHandler {
        target: "notif"

        function dismissLatest(): void { root._call(Notifications, "dismissLatest") }
        function dismissAll(): void { root._call(Notifications, "clear") }
        function toggleDnd(): void { root._call(Notifications, "toggleDnd") }
        function toggleHistory(): void { root._call(Notifications, "toggleHistory") }
        function test(summary: string, body: string): void { root._call(Notifications, "push", summary, body) }
    }

    // 7. Shell
    IpcHandler {
        target: "shell"

        function reloadHints(): void {
            console.info("[IPC] shell.reloadHints called")
        }

        function status(): string {
            return JSON.stringify({
                osdVisible: (typeof OSD !== "undefined" && OSD) ? Boolean(OSD.visible) : false,
                toastCount: (typeof Notifications !== "undefined" && Notifications && Notifications.items) ? Notifications.items.count : 0
            })
        }
    }
    // 8. Launcher
    IpcHandler {
        target: "launcher"
        function toggle(): void { if (root.launcher) root.launcher.toggle(); else root._call(Desktop, "toggleLauncher") }
        function open(): void { if (root.launcher) root.launcher.open(); else root._call(Desktop, "openLauncher") }
        function close(): void { if (root.launcher) root.launcher.close(); else root._call(Desktop, "closeLauncher") }
    }

}

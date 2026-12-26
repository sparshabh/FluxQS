pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

Singleton {
    id: apps

    // Workspace & focused window state (backed by Quickshell.Hyprland)
    readonly property int activeWorkspaceId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    readonly property var workspaces: {
        const list = Hyprland.workspaces ? Hyprland.workspaces.values : []
        const mapped = []
        for (let i = 0; i < list.length; i++) {
            const ws = list[i]
            if (!ws) continue
            const toplevelList = ws.toplevels ? ws.toplevels.values : []
            const appClasses = []
            for (let j = 0; j < toplevelList.length; j++) {
                const tl = toplevelList[j]
                if (!tl) continue
                const cls = (tl.lastIpcObject && (tl.lastIpcObject.class || tl.lastIpcObject.initialClass)) || ""
                if (cls) appClasses.push(cls)
            }
            mapped.push({
                id: ws.id,
                name: ws.name || String(ws.id),
                monitor: ws.monitor ? ws.monitor.name : "",
                active: ws.active,
                focused: ws.focused,
                urgent: ws.urgent,
                occupied: toplevelList.length > 0,
                windowCount: toplevelList.length,
                apps: appClasses
            })
        }
        mapped.sort((a, b) => a.id - b.id)
        return mapped
    }

    readonly property var windows: {
        const list = Hyprland.toplevels ? Hyprland.toplevels.values : []
        const mapped = []
        for (let i = 0; i < list.length; i++) {
            const tl = list[i]
            if (!tl) continue
            const ipc = tl.lastIpcObject || {}
            const appClass = ipc.class || ipc.initialClass || ""
            mapped.push({
                id: tl.address,
                address: tl.address,
                title: tl.title || ipc.title || "",
                appClass: appClass,
                workspaceId: tl.workspace ? tl.workspace.id : -1,
                monitor: tl.monitor ? tl.monitor.name : "",
                icon: resolveIcon(appClass),
                active: tl.activated,
                urgent: tl.urgent
            })
        }
        return mapped
    }

    readonly property string activeWindowTitle: {
        const tl = Hyprland.activeToplevel
        if (!tl) return ""
        return tl.title || (tl.lastIpcObject && tl.lastIpcObject.title) || ""
    }

    readonly property string activeWindowClass: {
        const tl = Hyprland.activeToplevel
        if (!tl || !tl.lastIpcObject) return ""
        return tl.lastIpcObject.class || tl.lastIpcObject.initialClass || ""
    }

    readonly property string activeWindowIcon: activeWindowClass ? resolveIcon(activeWindowClass) : ""

    // Installed desktop applications (for Launcher / Start Menu)
    readonly property var allEntries: {
        const values = DesktopEntries.applications ? DesktopEntries.applications.values : []
        return values.filter(entry => entry && !entry.noDisplay)
    }

    function searchApps(query) {
        const q = (query || "").trim().toLowerCase()
        if (!q)
            return allEntries

        return allEntries.filter(entry => {
            if (!entry) return false
            const name = (entry.name || "").toLowerCase()
            const generic = (entry.genericName || "").toLowerCase()
            const comment = (entry.comment || "").toLowerCase()
            const id = (entry.id || "").toLowerCase()
            return name.includes(q) || generic.includes(q) || comment.includes(q) || id.includes(q)
        })
    }

    function resolveIcon(appIdOrClass) {
        if (!appIdOrClass)
            return "application-x-executable"

        const direct = DesktopEntries.heuristicLookup(appIdOrClass)
        if (direct && direct.icon)
            return direct.icon

        const needle = appIdOrClass.toLowerCase()
        const values = DesktopEntries.applications ? DesktopEntries.applications.values : []
        for (let i = 0; i < values.length; i++) {
            const entry = values[i]
            if (!entry) continue
            const id = (entry.id || "").toLowerCase()
            const name = (entry.name || "").toLowerCase()
            const startupClass = (entry.startupClass || "").toLowerCase()
            if (id === needle || id.endsWith("." + needle) || name === needle || startupClass === needle) {
                return entry.icon || needle
            }
        }
        return needle
    }

    function launch(entry) {
        if (!entry) return
        if (typeof entry.execute === "function") {
            entry.execute()
        } else if (entry.command && entry.command.length > 0) {
            Quickshell.execDetached(entry.command)
        }
    }

    function launchCommand(cmdArray) {
        if (cmdArray && cmdArray.length > 0) {
            Quickshell.execDetached(cmdArray)
        }
    }

    function focusWorkspace(workspaceId) {
        Hyprland.dispatch("workspace " + workspaceId)
    }

    function focusWindow(windowId) {
        if (!windowId) return
        const target = String(windowId).startsWith("address:")
            ? String(windowId)
            : ("address:" + String(windowId))
        Hyprland.dispatch("focuswindow " + target)
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (!event) return
            const name = event.name
            if (name === "workspace" || name === "workspacev2"
                || name === "createworkspace" || name === "destroyworkspace"
                || name === "focusedmon" || name === "moveworkspace") {
                Hyprland.refreshWorkspaces()
            } else if (name === "openwindow" || name === "closewindow"
                || name === "movewindow" || name === "windowtitle"
                || name === "activewindow" || name === "activewindowv2") {
                Hyprland.refreshToplevels()
            }
        }
    }
}

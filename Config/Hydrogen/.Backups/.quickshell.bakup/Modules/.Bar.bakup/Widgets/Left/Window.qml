import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Components.Animations
import qs.Components.Containers
import qs.Components.Controls
import qs.Components.Icons
import qs.Services as Services
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

Pill {
    id: windowPill

    readonly property var currentWorkspace: {
        const fw = Hyprland.focusedWorkspace
        if (fw && fw.id !== undefined) return fw
        const mws = Hyprland.focusedMonitor?.activeWorkspace
        if (mws && mws.id !== undefined) return mws
        return null
    }

    readonly property int currentWorkspaceId: {
        const id = currentWorkspace?.id ?? currentWorkspace?.name ?? Services.Desktop?.activeWorkspace ?? 1
        const n = Number(id)
        return isNaN(n) ? 1 : n
    }

    readonly property var focusedHyprWindow: {
        const list = Hyprland.toplevels?.values ?? []
        const activeWsId = currentWorkspaceId
        for (let i = 0; i < list.length; i++) {
            const w = list[i]
            if (!w || !w.activated) continue
            const wsId = w.workspace?.id ?? w.monitor?.activeWorkspace?.id ?? activeWsId
            if (Number(wsId) === activeWsId) return w
        }
        return null
    }

    readonly property var activeWaylandWindow: {
        if (focusedHyprWindow) return ToplevelManager.activeToplevel ?? null
        return null
    }

    readonly property bool isDesktop: focusedHyprWindow === null && activeWaylandWindow === null

    readonly property string appName: {
        if (isDesktop) return "Desktop"
        const raw = (
            focusedHyprWindow?.lastIpcObject?.class ??
            focusedHyprWindow?.class ??
            activeWaylandWindow?.appId ??
            "Window"
        ).trim()
        if (!raw) return "Window"
        const parts = raw.split(".")
        const base = parts[parts.length - 1]
        return base.charAt(0).toUpperCase() + base.slice(1)
    }

    readonly property string workspaceLabel: {
        const wsObj = focusedHyprWindow?.workspace ?? currentWorkspace
        if (wsObj && typeof wsObj === "object") {
            const num = wsObj.id ?? wsObj.name
            if (num !== undefined && num !== null && String(num).length > 0)
                return "Workspace " + num
        }
        return "Workspace " + currentWorkspaceId
    }

    readonly property string iconSource: {
        if (isDesktop) return ""
        const id = (
            focusedHyprWindow?.lastIpcObject?.class ??
            focusedHyprWindow?.class ??
            activeWaylandWindow?.appId ??
            ""
        ).toLowerCase()
        if (id) {
            const entry = Quickshell.iconPath(id, true)
            if (entry) return entry
            const base = id.split(".").pop()
            const baseEntry = Quickshell.iconPath(base, true)
            if (baseEntry) return baseEntry
        }
        return ""
    }

    padding: Variables.pillPadding
    radius: Variables.pillRadius
    color: Colors.surface_container_lowest
    implicitWidth: Math.min(contentRow.implicitWidth + Variables.windowPillWidthExtra, Variables.windowMaxWidth)
    implicitHeight: parent?.height ?? Variables.exclusiveZone

    Behavior on color { CAnim {} }

    Row {
        id: contentRow
        anchors.centerIn: parent
        spacing: Positions.windowContentSpacing

        Item {
            width: Variables.windowIconSize
            height: Variables.windowIconSize
            anchors.verticalCenter: parent.verticalCenter

            Icon {
                anchors.centerIn: parent
                visible: windowPill.isDesktop
                name: "desktop_windows"
                size: Variables.windowIconSize
                color: Colors.primary
            }

            Image {
                id: appIcon
                anchors.fill: parent
                visible: !windowPill.isDesktop && status === Image.Ready
                source: windowPill.iconSource
                sourceSize: Qt.size(Variables.windowIconSize * 2, Variables.windowIconSize * 2)
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }

            Icon {
                anchors.centerIn: parent
                visible: !windowPill.isDesktop && !appIcon.visible
                name: "terminal"
                size: Variables.windowIconSize - 2
                color: Colors.primary
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Positions.windowTextSpacing

            StyledText {
                text: windowPill.appName
                font.pixelSize: Variables.windowTitleFontSize
                font.weight: Font.DemiBold
                color: Colors.on_surface
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            StyledText {
                text: windowPill.workspaceLabel
                font.pixelSize: Variables.windowWorkspaceFontSize
                font.weight: Font.Normal
                color: Colors.on_surface_variant
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }
}

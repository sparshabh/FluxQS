import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Components.Animations
import qs.Components.Containers
import qs.Modules.Bar

Pill {
    id: workspacesPill

    readonly property int count: Variables.workspaceCount > 0 ? Variables.workspaceCount : 10
    readonly property int activeId: Hyprland.focusedWorkspace?.id ?? 1

    function isOccupied(wsId) {
        const list = Hyprland.workspaces?.values ?? []
        for (let i = 0; i < list.length; i++) {
            const ws = list[i]
            if (ws && ws.id === wsId) {
                const windows = ws.lastIpcObject?.windows
                if (typeof windows === "number") return windows > 0
                return true
            }
        }
        return false
    }

    function switchTo(wsId) {
        if (wsId === activeId) return
        dispatchProc.exec(["sh", "-c", "hyprctl dispatch \"hl.dsp.focus({ workspace = " + wsId + " })\""])
    }

    Process {
        id: dispatchProc

        function exec(cmd) {
            running = false
            command = cmd
            running = true
        }
    }

    padding: Variables.pillPadding
    radius: Variables.pillRadius
    color: Colors.surface_container_lowest
    border.width: 0
    implicitHeight: parent?.height ?? Variables.exclusiveZone
    implicitWidth: wsRow.implicitWidth + Variables.pillPadding * 2 + 8

    Behavior on color { CAnim {} }

    Row {
        id: wsRow
        anchors.centerIn: parent
        spacing: Variables.workspaceSpacing

        Repeater {
            model: workspacesPill.count

            Item {
                id: wsSlot
                required property int index

                readonly property int wsId: index + 1
                readonly property bool isActive: workspacesPill.activeId === wsId
                readonly property bool occupied: workspacesPill.isOccupied(wsId)

                width: Variables.workspaceSlotSize + 2
                height: Variables.workspaceSlotSize + 2
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    id: slotBg
                    anchors.fill: parent
                    radius: Variables.iconButtonRadius
                    color: {
                        if (wsSlot.isActive) return Colors.primary
                        if (wsSlot.occupied) {
                            return wsMouse.containsMouse
                                ? Colors.surface_container_highest
                                : Colors.surface_container_high
                        }
                        return wsMouse.containsMouse ? Colors.surface_container_low : "transparent"
                    }

                    Behavior on color { CAnim {} }
                }

                Text {
                    anchors.centerIn: parent
                    text: wsSlot.wsId
                    font.family: "Google Sans Flex"
                    font.pixelSize: Variables.workspaceFontSize
                    font.weight: wsSlot.isActive ? Font.Bold : (wsSlot.occupied ? Font.Medium : Font.Normal)
                    color: {
                        if (wsSlot.isActive) return Colors.on_primary
                        if (wsSlot.occupied) return Colors.on_surface
                        return Colors.on_surface_variant
                    }

                    Behavior on color { CAnim {} }
                }

                MouseArea {
                    id: wsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: workspacesPill.switchTo(wsSlot.wsId)
                    onWheel: wheel => {
                        if (wheel.angleDelta.y > 0) {
                            workspacesPill.switchTo(Math.max(1, workspacesPill.activeId - 1))
                        } else if (wheel.angleDelta.y < 0) {
                            workspacesPill.switchTo(Math.min(workspacesPill.count, workspacesPill.activeId + 1))
                        }
                    }
                }
            }
        }
    }
}

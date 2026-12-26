import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Modules.Bar
import qs.Components.Animations
import qs.Components.Icons

Item {
    id: root

    property int buttonSize: 22
    property int iconSize: 14
    property int spacing: 2
    property int pillPadding: 2

    signal lockRequested()
    signal powerRequested()

    implicitWidth: capsule.implicitWidth
    implicitHeight: capsule.implicitHeight

    Rectangle {
        id: capsule
        anchors.centerIn: parent
        radius: height / 2
        implicitWidth: row.implicitWidth + root.pillPadding * 2
        implicitHeight: row.implicitHeight + root.pillPadding * 2
        color: Colors.surface_container_high

        Behavior on color { CAnim {} }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: root.spacing

            Rectangle {
                id: lockBtn
                Layout.preferredWidth: root.buttonSize
                Layout.preferredHeight: root.buttonSize
                radius: height / 2
                color: lockMouse.containsMouse ? Colors.primary : "transparent"

                Behavior on color { CAnim {} }

                Icon {
                    anchors.centerIn: parent
                    name: "lock"
                    size: root.iconSize
                    color: lockMouse.containsMouse ? Colors.on_primary : Colors.primary
                }

                MouseArea {
                    id: lockMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.lockRequested()
                        Quickshell.execDetached(["loginctl", "lock-session"])
                    }
                }
            }

            Rectangle {
                id: powerBtn
                Layout.preferredWidth: root.buttonSize
                Layout.preferredHeight: root.buttonSize
                radius: height / 2
                color: powerMouse.containsMouse ? Colors.primary : "transparent"

                Behavior on color { CAnim {} }

                Icon {
                    anchors.centerIn: parent
                    name: "power_settings_new"
                    size: root.iconSize
                    color: powerMouse.containsMouse ? Colors.on_primary : Colors.primary
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.powerRequested()
                        Quickshell.execDetached(["systemctl", "poweroff"])
                    }
                }
            }
        }
    }
}

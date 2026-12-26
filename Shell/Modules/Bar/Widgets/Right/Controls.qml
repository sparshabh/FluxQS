import QtQuick
import QtQuick.Layouts
import qs.Components.Animations
import qs.Modules.Bar
import qs.Services
import qs.Components.Icons

Rectangle {
    id: pill

    property bool active: false
    property bool notificationsMuted: false

    signal clicked()

    visible: true
    implicitHeight: parent ? parent.height : 28
    implicitWidth: row.implicitWidth + 16
    radius: height / 2
    color: active
        ? Colors.primary
        : (mouse.containsMouse ? Colors.surface_container_low : "transparent")

    Behavior on color { CAnim {} }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: (typeof Variables !== "undefined" && Variables.pillSpacing) ? Variables.pillSpacing : 8

        Icon {
            name: Network.iconName
            size: 15
            tint: true
            color: pill.active ? Colors.primary : Colors.primary
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            Layout.alignment: Qt.AlignVCenter
            opacity: (Network.hasEthernet || Network.wifiConnected) ? 1.0 : 0.45
        }

        Icon {
            name: (Bluetooth.powered ?? false) ? "bluetooth" : "bluetooth_disabled"
            size: 15
            tint: true
            color: pill.active ? Colors.primary : Colors.primary
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            Layout.alignment: Qt.AlignVCenter
            opacity: (Bluetooth.powered ?? false) ? 1.0 : 0.45
        }

        Icon {
            name: (Audio.muted ?? false) ? "volume_off" : "volume_up"
            size: 15
            tint: true
            color: pill.active ? Colors.primary : Colors.primary
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            Layout.alignment: Qt.AlignVCenter
            opacity: (Audio.muted ?? false) ? 0.65 : 1.0
        }

        Icon {
            name: pill.notificationsMuted ? "notifications_off" : "notifications"
            size: 15
            tint: true
            color: pill.active ? Colors.primary : Colors.primary
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            Layout.alignment: Qt.AlignVCenter
            opacity: pill.notificationsMuted ? 0.65 : 1.0
        }

        Icon {
            name: PowerProfile.iconName
            size: 15
            tint: true
            color: pill.active ? Colors.primary : Colors.primary
            Layout.preferredWidth: 15
            Layout.preferredHeight: 15
            Layout.alignment: Qt.AlignVCenter
            opacity: PowerProfile.available ? 1.0 : 0.45
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: pill.clicked()
    }
}

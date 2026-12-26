import QtQuick
import Quickshell
import qs.Modules.Bar
import qs.Services

Item {
    id: batteryRoot

    readonly property color pillFill: Qt.rgba(Colors.primary.r, Colors.primary.g, Colors.primary.b, 0.88)
    readonly property color pillContent: Colors.on_primary

    visible: Battery.available
    implicitWidth: visible ? pill.implicitWidth : 0
    implicitHeight: 24

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutExpo
        }
    }

    Rectangle {
        id: pill
        anchors.verticalCenter: parent.verticalCenter
        height: 22
        implicitWidth: contentRow.implicitWidth + 14
        radius: height / 2
        color: batteryRoot.pillFill
        border.width: 0

        scale: 1.0

        Behavior on scale {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutBack
                easing.overshoot: 1.4
            }
        }

        Row {
            id: contentRow
            anchors.centerIn: parent
            spacing: 3

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.iconName
                font.family: "Material Symbols Rounded"
                font.pixelSize: 14
                color: batteryRoot.pillContent
                font.variableAxes: ({ "FILL": 1, "GRAD": 0, "opsz": 24 })
}

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.percentage + "%"
                font.family: "Google Sans Flex"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: batteryRoot.pillContent
            }
        }
    }
}

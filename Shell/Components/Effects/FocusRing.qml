import QtQuick
import qs.Components

// Keyboard focus outline.
Rectangle {
    property bool active: false
    property var target: parent

    color: "transparent"
    border.width: 1
    border.color: Colors.primary
    radius: target && target.radius !== undefined ? target.radius : 0
    visible: active
    anchors.fill: target
    anchors.margins: -2
}

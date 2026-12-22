import QtQuick
import qs.Components
import qs.Components.Icons
import qs.Components.Effects
import qs.Settings.User as UserSettings

StyledRect {
    id: root

    signal clicked()

    property string icon: ""
    property string text: ""
    property int iconSize: 18
    property color contentColor: Colors.text
    property bool hovered: false
    property bool focused: false

    color: hovered ? Colors.surface_container_low : Colors.surface_container_lowest
    radius: UserSettings.Appearance.radius
    implicitWidth: row.implicitWidth + UserSettings.Appearance.padding * 2
    implicitHeight: row.implicitHeight + UserSettings.Appearance.padding

    Row {
        id: row
        anchors.centerIn: parent
        spacing: UserSettings.Appearance.spacing

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: root.iconSize
            color: root.contentColor
        }
        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.contentColor
            visible: text.length > 0
        }
    }

    StateLayer {
        anchors.fill: parent
        radius: root.radius
        hovered: root.hovered
        focused: root.focused
        pressed: mouse.pressed
    }
    FocusRing { active: root.focused; target: root }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.clicked()
    }
}
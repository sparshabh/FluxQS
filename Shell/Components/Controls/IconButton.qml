import QtQuick
import qs.Components
import qs.Components.Icons
import qs.Components.Effects
import qs.Settings.User as UserSettings

StyledRect {
    id: root

    signal clicked()

    property string icon: ""
    property int iconSize: 20
    property color contentColor: Colors.primary
    property bool hovered: false
    property bool focused: false

    color: hovered ? Colors.surface_container_low : Colors.surface_container_lowest
    radius: UserSettings.Appearance.radiusLarge
    implicitWidth: iconSize + UserSettings.Appearance.padding * 2
    implicitHeight: iconSize + UserSettings.Appearance.padding * 2

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.contentColor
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
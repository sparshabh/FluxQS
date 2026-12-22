import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Controls

// Compact rounded pill surface used by the bar.
StyledRect {
    id: root

    property int padding: 6

    default property alias contentChildren: content.data

    color: Colors.surface_container_lowest
    radius: UserSettings.Appearance.radiusLarge
    border.width: 0
    implicitWidth: content.implicitWidth + padding * 2
    implicitHeight: content.implicitHeight + padding * 2

    Item {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
    }
}

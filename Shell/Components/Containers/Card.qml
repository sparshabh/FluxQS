import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Controls

StyledRect {
    id: root

    property int padding: UserSettings.Appearance.padding
    default property alias contentChildren: content.data

    color: Colors.surface_container_lowest
    radius: UserSettings.Appearance.radiusLarge
    border.width: 1
    border.color: Colors.outline_variant
    implicitWidth: content.implicitWidth + padding * 2
    implicitHeight: content.implicitHeight + padding * 2

    Item {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
    }
}

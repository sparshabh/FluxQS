import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Controls

// Vertically stacked section with themed spacing.
StyledRect {
    id: root

    property int padding: UserSettings.Appearance.padding
    property int spacing: UserSettings.Appearance.spacing
    default property alias contentChildren: column.data

    color: Colors.surface_container_lowest
    radius: UserSettings.Appearance.radius
    implicitWidth: column.implicitWidth + padding * 2
    implicitHeight: column.implicitHeight + padding * 2

    Column {
        id: column
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: root.spacing
    }
}

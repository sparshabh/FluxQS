import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Animations

// Themed Rectangle with the shared corner radius and animated colour.
Rectangle {
    color: Colors.surface_container_lowest
    radius: UserSettings.Appearance.radius

    Behavior on color {
        CAnim {}
    }
}

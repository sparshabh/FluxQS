import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Animations

// Themed Text: body font, theme foreground colour, animated colour.
Text {
    color: Colors.text
    renderType: Text.NativeRendering
    textFormat: Text.PlainText
    font: UserSettings.Appearance.font

    Behavior on color {
        CAnim {}
    }
}
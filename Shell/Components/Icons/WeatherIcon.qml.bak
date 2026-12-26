import QtQuick
import qs.Components.Icons

// Weather glyph backed by Material Symbols. Maps the 11 shell states (plus the
// service's hyphenated / underscore codes) to font ligatures.
Icon {
    id: root

    property string state: "clear"

    readonly property string normalized: {
        switch (root.state) {
        case "sunny": return "sunny"
        case "clear-night": return "clear_night"
        case "night": return "clear_night"
        case "partly":
        case "partly-cloudy":
        case "partly_cloudy_day": return "partly_cloudy_day"
        case "partly-night":
        case "partly-cloudy-night":
        case "partly_cloudy_night": return "partly_cloudy_night"
        case "cloud": return "cloud"
        case "cloudy": return "cloudy"
        case "rain":
        case "rainy": return "rainy"
        case "snow":
        case "weather_snowy": return "weather_snowy"
        case "storm":
        case "thunderstorm": return "thunderstorm"
        case "fog":
        case "foggy": return "foggy"
        case "clear":
        default: return "clear_day"
        }
    }

    name: root.normalized
}

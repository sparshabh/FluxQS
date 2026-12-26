import QtQuick
import qs.Services as Services
import qs.Settings.User as UserSettings
import qs.Components.Controls
import qs.Components.Icons
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

Row {
    id: root

    spacing: Positions.weatherSpacing

    readonly property bool isNight: {
        if (Services.Weather && Services.Weather.loaded)
            return !Services.Weather.isDay
        const hr = new Date().getHours()
        return hr < 6 || hr >= 18
    }

    readonly property string weatherState: {
        if (Services.Weather && Services.Weather.loaded && Services.Weather.iconCode)
            return Services.Weather.iconCode
        return root.isNight ? "clear-night" : "clear"
    }

    readonly property color weatherColor: {
        if (Services.Weather && Services.Weather.loaded && Services.Weather.weatherColor)
            return Services.Weather.weatherColor
        return root.isNight ? Colors.tertiary : Colors.primary
    }

    readonly property string temperatureText: {
        if (!Services.Weather || !Services.Weather.loaded)
            return "--"
        const value = Math.round(Number(Services.Weather.temperature))
        const unit = Services.Weather.unit === "imperial" ? "°F" : "°C"
        return value + (UserSettings.Weather.showUnit ? " " + unit : "")
    }

    WeatherIcon {
                anchors.verticalCenter: parent.verticalCenter
                size: 18
                condition: Services.Weather?.condition ?? ""
                owmId: Services.Weather?.currentOwmId ?? 800
                isDay: Services.Weather?.isDay ?? true
            }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.temperatureText
        font.family: UserSettings.Appearance.fontFamily
        font.weight: UserSettings.Appearance.fontWeightMedium
        font.pixelSize: UserSettings.Appearance.fontSize + 1
        color: Colors.on_surface
    }
}

import QtQuick
import Quickshell

Item {
    id: root

    property string condition: ""
    property int owmId: 800
    property bool isDay: true
    property int size: 18

    readonly property string weatherDir: Qt.resolvedUrl("../../Assets/Weather/")

    readonly property string iconName: {
        const id = Number(owmId)
        const c = String(condition || "").toLowerCase().trim()

        if (id >= 200 && id < 230) return "thunderstorms"
        if (id >= 230 && id < 300) return "strong_thunderstorms"
        if (id >= 300 && id < 400) return "drizzle"
        if (id === 500 || id === 520) return root.isDay ? "rain_with_sunny" : "rain_with_cloudy"
        if (id === 501 || id === 521) return "cloudy_with_rain"
        if (id >= 502 && id <= 531) return "heavy_rain"
        if (id === 511) return "icy"
        if (id === 600 || id === 620) return root.isDay ? "snow_with_sunny" : "snow_with_cloudy"
        if (id === 601 || id === 621) return "cloudy_with_snow"
        if (id === 602 || id === 622) return "heavy_snow"
        if (id === 611 || id === 612 || id === 613) return "sleet_hail"
        if (id === 615 || id === 616) return "rain_with_snow"
        if (id >= 701 && id <= 762) return "cloudy"
        if (id === 771) return "windy"
        if (id === 781) return "tornado"
        if (id === 800) return root.isDay ? "sunny" : "clear_night"
        if (id === 801) return root.isDay ? "mostly_sunny" : "partly_cloudy"
        if (id === 802) return "partly_cloudy"
        if (id === 803) return root.isDay ? "cloudy_with_sunny" : "cloudy"
        if (id === 804) return "cloudy"

        if (c.includes("thunder")) return "thunderstorms"
        if (c.includes("drizzle")) return "drizzle"
        if (c.includes("rain")) return "cloudy_with_rain"
        if (c.includes("snow")) return "cloudy_with_snow"
        if (c.includes("wind")) return "windy"
        if (c.includes("cloud") || c.includes("overcast") || c.includes("mist") || c.includes("fog"))
            return "cloudy"
        return root.isDay ? "sunny" : "clear_night"
    }

    implicitWidth: size
    implicitHeight: size

    Image {
        id: svgIcon
        anchors.fill: parent
        source: root.weatherDir + root.iconName + ".svg"
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}

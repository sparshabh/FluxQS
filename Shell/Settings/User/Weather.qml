pragma Singleton

import QtQuick
import Quickshell

// User-configurable weather widget settings.
// Location itself is detected by Services/Location.qml.
Singleton {
    id: weather

    property string apiKey: Quickshell.env("OWM_API_KEY") || "a7854f4e7bbbf9792c54dd2c72e915e9"
    property string units: "metric"        // "metric" | "imperial"
    property int pollInterval: 60000      // refresh interval (ms)
    property int forecastDays: 5
    property int hourlyHours: 24
    property bool showCondition: true
    property bool showFeelsLike: false
    property bool showUnit: true
    property bool roundTemperature: false
    property bool showIcon: true
}

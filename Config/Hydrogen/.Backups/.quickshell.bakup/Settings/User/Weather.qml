pragma Singleton

import QtQuick
import Quickshell

// User-configurable weather widget settings.
// Location itself is detected by Services/Location.qml.
Singleton {
    id: weather

    property string apiKey: Quickshell.env("OWM_API_KEY") || "cf01ac3ee54e2d1c2042e0431f1e537f"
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

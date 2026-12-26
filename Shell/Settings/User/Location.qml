pragma Singleton

import QtQuick
import Quickshell

// User-configurable location for weather and anything else geolocation based.
// Location detection itself lives in Services/Location.qml.
Singleton {
    id: location

    // false: detect from the public IP, true: always use the values below
    property bool manual: false

    // Manual location (used when manual is true)
    property real latitude: 27.5735
    property real longitude: 84.5600
    property string city: "Khairahani"
    property string region: "Bagmati"
    property string country: "Nepal"

    // Ask for the IP based location once at startup
    property bool detectOnStartup: true

    // Used when detection fails and manual is false
    // (set latitude/longitude to 0 to disable the fallback)
    property real fallbackLatitude: 27.5735
    property real fallbackLongitude: 84.5600
    property string fallbackCity: "Khairahani"

    // Refetch the detected location periodically (0 = never)
    property int refreshInterval: 3600000      // 1 hour
}

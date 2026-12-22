pragma Singleton

import QtQuick
import Quickshell

// User-configurable clock / date widget settings.
Singleton {
    id: clock

    property string timeFormat: "hh:mm AP"    // Qt date format string
    property string dateFormat: "dddd, MMMM d"
    property bool showSeconds: false
    property bool showDate: true
    property bool showTimeIcon: false
    property bool showDateIcon: false
    property string separator: "•"
    property int tickInterval: 1000
}

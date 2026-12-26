import QtQuick

// Elevation shadows are disabled shell-wide: this is an inert placeholder that
// keeps the type available without drawing a drop shadow.
Item {
    property Item target: parent
    visible: false
}

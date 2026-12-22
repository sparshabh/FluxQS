import QtQuick

// Glow is disabled shell-wide: inert placeholder without any drawn effect.
Item {
    property Item target: parent
    property color glowColor: "transparent"
    visible: false
}

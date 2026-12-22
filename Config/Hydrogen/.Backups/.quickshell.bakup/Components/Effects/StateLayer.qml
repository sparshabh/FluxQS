import QtQuick

// Interaction overlay is disabled: buttons animate their own opaque fill
// instead of drawing a translucent layer on top.
Item {
    property bool hovered: false
    property bool pressed: false
    property bool focused: false
    property real hoverOpacity: 0
    property real pressOpacity: 0
    visible: false
}

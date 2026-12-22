import QtQuick
import Qt5Compat.GraphicalEffects
import qs.Modules.Bar

Item {
    id: root

    property int iconSize: Variables.win12IconSize
    property color iconColor: Colors.primary

    implicitWidth: iconSize
    implicitHeight: iconSize
    width: iconSize
    height: iconSize

    Image {
        id: win12Source
        anchors.fill: parent
        source: Qt.resolvedUrl("../../../../Assets/icons/Custom/win12.svg")
        sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: win12Source
        source: win12Source
        color: root.iconColor
    }
}

import QtQuick
import Qt5Compat.GraphicalEffects
import Quickshell.Io
import qs.Modules.Bar

Item {
    id: root

    property int iconSize: Variables.hydrogenIconSize
    property color iconColor: Colors.primary

    implicitWidth: iconSize
    implicitHeight: iconSize
    width: iconSize
    height: iconSize

    Image {
        id: hydrogenSource
        anchors.fill: parent
        source: Qt.resolvedUrl("../../../../Assets/Custom/hydrogen.svg")
        sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: hydrogenSource
        source: hydrogenSource
        color: root.iconColor
    }
}

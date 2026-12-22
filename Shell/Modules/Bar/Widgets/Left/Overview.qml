import QtQuick
import qs.Modules.Bar

Item {
    id: root

    property int iconSize: Variables.overviewIconSize

    implicitWidth: iconSize
    implicitHeight: iconSize
    width: iconSize
    height: iconSize

    Image {
        anchors.centerIn: parent
        width: root.iconSize
        height: root.iconSize
        source: Qt.resolvedUrl("../../../../Assets/icons/Custom/overview.svg")
        sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}

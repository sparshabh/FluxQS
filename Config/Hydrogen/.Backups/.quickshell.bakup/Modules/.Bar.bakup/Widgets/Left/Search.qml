import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Components.Animations
import qs.Modules.Bar

Rectangle {
    id: searchWidget

    property real pillRadius: Variables.searchRadius

    signal clicked()

    implicitHeight: Variables.searchHeight
    implicitWidth: Math.max(Variables.searchMinWidth, contentRow.implicitWidth + Variables.searchWidthPadding)
    radius: pillRadius

    color: searchArea.containsMouse ? Colors.surface_bright : Colors.surface_container_high

    Behavior on color { CAnim {} }

    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: Variables.searchContentSpacing

        Image {
            Layout.preferredWidth: Variables.searchIconSize
            Layout.preferredHeight: Variables.searchIconSize
            source: Qt.resolvedUrl("../../../../Assets/icons/Custom/search.svg")
            sourceSize: Qt.size(Variables.searchIconSize, Variables.searchIconSize)
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            text: "Search"
            font.family: "Google Sans Flex"
            font.pixelSize: 12
            font.weight: Font.Medium
            color: Colors.on_surface
        }
    }

    MouseArea {
        id: searchArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: searchWidget.clicked()
    }
}

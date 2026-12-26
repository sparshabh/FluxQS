import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Components.Animations
import qs.Modules.Bar
import qs.Services

Rectangle {
    id: searchWidget

    property real pillRadius: Variables.searchRadius

    signal clicked()

    function updateAnchor() {
        const p = searchWidget.mapToItem(null, 0, searchWidget.height)
        IPC.launcherAnchorX = p.x
        IPC.launcherAnchorY = p.y
    }

    function watchAncestors(item) {
        while (item) {
            item.xChanged.connect(searchWidget.updateAnchor)
            item.yChanged.connect(searchWidget.updateAnchor)
            item.widthChanged.connect(searchWidget.updateAnchor)
            item.heightChanged.connect(searchWidget.updateAnchor)
            item = item.parent
        }
    }

    Component.onCompleted: {
        updateAnchor()
        watchAncestors(searchWidget.parent)
        Qt.callLater(updateAnchor)
    }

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
            source: Qt.resolvedUrl("../../../../Assets/Custom/search.svg")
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

    onXChanged: updateAnchor()
    onYChanged: updateAnchor()
    onWidthChanged: updateAnchor()
    onHeightChanged: updateAnchor()

    MouseArea {
        id: searchArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            searchWidget.updateAnchor()
            Quickshell.execDetached(["qs", "ipc", "call", "launcher", "toggle"])
        }
    }
}

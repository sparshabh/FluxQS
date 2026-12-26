import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.Services as Services

PanelWindow {
    id: root
    visible: false
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#40000000"
    WlrLayershell.namespace: "quickshell-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    readonly property bool muted: dataModel.muted
    readonly property var categories: ["All", "Apps", "Files", "Commands", "Clipboard"]
    readonly property var symbols: ["menu", "apps", "folder", "terminal", "content_paste"]

    function toggle() { visible = !visible }
    function selectTab(index) {
        dataModel.tab = index
        search.clear()
        search.forceActiveFocus()
    }
    onVisibleChanged: {
        if (visible) {
            selectTab(0)
            list.currentIndex = 0
            list.positionViewAtBeginning()
            appear.restart()
        } else {
            search.clear()
            dataModel.tab = 0
        }
    }
    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle() }
        function close(): void { root.visible = false }
    }
    LauncherModel {
        id: dataModel
        query: search.text.trim()
        onDismiss: root.visible = false
        onResultsChanged: if (list) list.currentIndex = results.length ? 0 : -1
    }

    component Label: Text {
        font.family: "Google Sans Flex"
        font.pixelSize: 14
        color: Colors.on_surface
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Symbol: Label {
        font.family: "Material Symbols Rounded"
        font.pixelSize: 19
        color: Colors.primary
    }
    component Badge: Rectangle {
        property alias text: caption.text
        implicitWidth: caption.implicitWidth + 14
        implicitHeight: 23
        color: Colors.surface_container_high
        radius: 7
        Label {
            id: caption
            anchors.centerIn: parent
            font.family: "JetBrains Mono"
            font.pixelSize: 11
        }
    }
    component AppIcon: Image {
        required property var app
        source: app ? Quickshell.iconPath(app.icon || "application-x-executable", "application-x-executable") : ""
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
    }

    MouseArea { anchors.fill: parent; onClicked: root.visible = false }
    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(720, parent.width - 24)
        height: Math.min(590, parent.height - 24)
        radius: 32
        color: Colors.surface_container_low
        border.color: Colors.outline_variant
        NumberAnimation { id: appear; target: panel; property: "scale"; from: 0.965; to: 1; duration: 170; easing.type: Easing.OutCubic }
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 21
            spacing: 13
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 64
                radius: 32
                color: Colors.surface_container_high
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 22
                    anchors.rightMargin: 18
                    spacing: 14
                    Symbol { text: dataModel.tab === 3 ? "terminal" : "search"; font.pixelSize: 25 }
                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        font.family: "Google Sans Flex"
                        font.pixelSize: 20
                        color: Colors.on_surface
                        selectionColor: Colors.primary_container
                        clip: true
                        focus: true
                        Label {
                            visible: !search.text && !search.preeditText
                            color: Colors.on_surface_variant
                            font.pixelSize: 20
                            text: ["Search anything…", "Search applications…", "Find files…", "Run a system action…", "Search clipboard…"][dataModel.tab]
                        }
                        Keys.onPressed: event => {
                            const key = event.key
                            const ctrl = event.modifiers & Qt.ControlModifier
                            event.accepted = true
                            if (key === Qt.Key_Escape) root.visible = false
                            else if (key === Qt.Key_Return || key === Qt.Key_Enter) dataModel.activate(list.currentIndex)
                            else if (key === Qt.Key_Down) list.incrementCurrentIndex()
                            else if (key === Qt.Key_Up) list.decrementCurrentIndex()
                            else if (key === Qt.Key_Tab || key === Qt.Key_Backtab)
                                root.selectTab((dataModel.tab + (key === Qt.Key_Tab ? 1 : 4)) % 5)
                            else if (ctrl && key === Qt.Key_K) root.selectTab(3)
                            else if (ctrl && key >= Qt.Key_1 && key <= Qt.Key_9) dataModel.activate(key - Qt.Key_1)
                            else if (key === Qt.Key_Greater && !text) root.selectTab(3)
                            else event.accepted = false
                        }
                    }
                    Badge { text: "Esc"; TapHandler { onTapped: root.visible = false } }
                }
            }
            RowLayout {
                spacing: 6
                Repeater {
                    model: root.categories
                    Rectangle {
                        required property int index
                        required property string modelData
                        readonly property bool selected: dataModel.tab === index
                        implicitHeight: 34
                        implicitWidth: content.implicitWidth + 24
                        radius: 17
                        color: selected ? Colors.primary : hover.hovered ? Colors.surface_container_high : Colors.surface_container
                        Behavior on color { ColorAnimation { duration: 130 } }
                        Row {
                            id: content
                            anchors.centerIn: parent
                            spacing: 5
                            Symbol { text: root.symbols[index]; color: name.color; font.pixelSize: 16 }
                            Label { id: name; text: modelData; font.pixelSize: 13; color: selected ? Colors.on_primary : Colors.on_surface }
                        }
                        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: root.selectTab(index) }
                    }
                }
            }
            Label {
                id: pinTitle
                visible: dataModel.home && dataModel.pinned.length && panel.height >= 460
                text: "Pinned"
                color: Colors.on_surface_variant
            }
            Row {
                visible: pinTitle.visible
                Layout.fillWidth: true
                Repeater {
                    model: dataModel.pinned
                    Rectangle {
                        required property var modelData
                        width: parent.width / 7
                        height: 78
                        radius: 15
                        color: pinHover.hovered ? Colors.surface_container_high : "transparent"
                        AppIcon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 5
                            width: 42; height: 42
                            app: modelData
                            scale: pinHover.hovered ? 1.08 : 1
                            Behavior on scale { NumberAnimation { duration: 130 } }
                        }
                        Label { y: 54; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: modelData.name; font.pixelSize: 13 }
                        HoverHandler { id: pinHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: dataModel.launch(modelData) }
                        TapHandler { acceptedButtons: Qt.RightButton; onTapped: dataModel.pin(modelData) }
                    }
                }
            }
            RowLayout {
                Label {
                    Layout.fillWidth: true
                    color: Colors.on_surface_variant
                    text: dataModel.home ? (dataModel.hasRecent ? "Recent" : "Applications") : dataModel.tab === 3 ? "System Actions" : "Results"
                }
                Label { visible: !dataModel.home; text: list.count + (list.count === 1 ? " match" : " matches"); font.pixelSize: 12 }
            }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: dataModel.results
                keyNavigationWraps: true
                highlightMoveDuration: 100
                Label {
                    anchors.centerIn: parent
                    visible: !list.count
                    color: Colors.on_surface_variant
                    text: dataModel.tab === 2 ? (!dataModel.query ? "Type a file name to search your home folder" : dataModel.fileError || "No files found")
                        : dataModel.tab === 4 ? Services.Clipboard.error || "No clipboard entries" : "No matches"
                }
                delegate: Rectangle {
                    id: row
                    required property int index
                    required property var modelData
                    readonly property bool selected: ListView.isCurrentItem
                    width: list.width
                    height: dataModel.home ? 54 : 58
                    radius: 16
                    color: selected ? Colors.primary_container : rowHover.hovered ? Colors.surface_container_high : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 13
                        anchors.rightMargin: 16
                        spacing: 12
                        Rectangle {
                            implicitWidth: 36; implicitHeight: 36
                            radius: 11
                            color: Colors.surface_container_high
                            AppIcon { anchors.centerIn: parent; width: 26; height: 26; app: row.modelData.app || null }
                            Symbol { anchors.centerIn: parent; text: row.modelData.glyph || ""; font.pixelSize: 21 }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Label {
                                Layout.fillWidth: true
                                text: row.modelData.name
                                font.pixelSize: 16
                                font.weight: Font.Medium
                                color: row.selected ? Colors.on_primary_container : Colors.on_surface
                            }
                            Label { Layout.fillWidth: true; text: row.modelData.detail; font.pixelSize: 12; color: Colors.on_surface_variant }
                        }
                        Symbol { visible: row.selected; text: "keyboard_return"; color: Colors.on_primary_container }
                        Badge { visible: !row.selected && row.index < 9; text: "Ctrl+" + (row.index + 1) }
                    }
                    HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: dataModel.activate(row.index) }
                    TapHandler { acceptedButtons: Qt.RightButton; onTapped: if (row.modelData.app) dataModel.pin(row.modelData.app) }
                }
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Colors.outline_variant }
            RowLayout {
                spacing: 8
                Badge { text: "↑ ↓" }
                Label { text: "Navigate"; font.pixelSize: 12 }
                Badge { text: "Enter" }
                Label { text: dataModel.tab === 3 ? "Run" : dataModel.tab === 4 ? "Copy" : "Open"; font.pixelSize: 12 }
                Item { Layout.fillWidth: true }
                Badge { text: "Tab" }
                Label { text: "Switch"; font.pixelSize: 12 }
                Badge { text: "Ctrl K" }
                Label { text: "Actions"; font.pixelSize: 12 }
            }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.Components.Animations
import qs.Modules.Bar
import qs.Settings
import qs.Modules.Bar.Widgets

Item {
    id: trayRoot

    property bool expanded: false
    property var activeMenuItem: null
    property Item activeMenuAnchor: null
    readonly property int realItemCount: SystemTray.items.values.length
    readonly property int itemCount: Testmode.showTray ? Math.max(realItemCount, 1) : realItemCount

    visible: itemCount > 0
    implicitWidth: visible ? trayButton.width : 0
    implicitHeight: 26

    function closeMenuOnly() {
        activeMenuItem = null
        activeMenuAnchor = null
    }

    function closeAllPopouts() {
        activeMenuItem = null
        activeMenuAnchor = null
        expanded = false
    }

    onItemCountChanged: {
        if (itemCount === 0 && !expanded) closeAllPopouts()
    }

    onExpandedChanged: {
        if (!expanded) {
            activeMenuItem = null
            activeMenuAnchor = null
        }
    }

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 260
            easing.type: Easing.OutExpo
        }
    }

    QsMenuOpener {
        id: trayMenuOpener
        menu: trayRoot.activeMenuItem ? trayRoot.activeMenuItem.menu : null
    }

    // Toggle button (no outline)
    Item {
        id: trayButton
        width: 26
        height: 26
        anchors.verticalCenter: parent.verticalCenter
        scale: trayHover.pressed ? 0.90 : (trayHover.containsMouse ? 1.08 : 1.0)

        Behavior on scale {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
                easing.overshoot: 1.6
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Variables.iconButtonRadius
            color: trayHover.containsMouse || trayRoot.expanded
                ? Colors.surface_container_low
                : "transparent"
            border.width: 0

            Behavior on color {
                ColorAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: "keyboard_arrow_up"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 18
            color: Colors.on_surface
            rotation: trayRoot.expanded ? 180 : 0

            Behavior on rotation {
                NumberAnimation {
                    duration: 280
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.3
                }
            }
        }

        MouseArea {
            id: trayHover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (trayRoot.expanded) trayRoot.closeAllPopouts()
                else trayRoot.expanded = true
            }
        }
    }

    // Main floating tray icons popout
    PopupWindow {
        id: trayPopup
        visible: trayRoot.expanded
        color: "transparent"

        // Grab keyboard/focus when open so Esc works reliably (property names vary slightly by QS build)

        anchor.item: trayRoot
        anchor.rect.x: trayRoot.width / 2
        anchor.rect.y: -12
        anchor.edges: Edges.Top
        anchor.gravity: Edges.Top

        implicitWidth: Math.max(popupBox.implicitWidth + 24, 120)
        implicitHeight: popupBox.implicitHeight + 42

        onVisibleChanged: {
            if (visible) {
                popupBackdropScope.forceActiveFocus()
            }
        }

        FocusScope {
            id: popupBackdropScope
            anchors.fill: parent
            focus: true

            Keys.onEscapePressed: function(event) {
                event.accepted = true
                if (trayRoot.activeMenuItem !== null) {
                    trayRoot.closeMenuOnly()
                    popupBackdropScope.forceActiveFocus()
                } else {
                    trayRoot.closeAllPopouts()
                }
            }

            // Clicking anywhere outside the tray box closes everything
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: function(mouse) {
                    trayRoot.closeAllPopouts()
                }
            }

            Rectangle {
                id: popupBox
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4

                implicitWidth: Math.max(trayIconsRow.implicitWidth + 24, 60)
                implicitHeight: trayIconsRow.implicitHeight + 18
                radius: 14
                color: Colors.surface_container_lowest
                border.width: 0

                transformOrigin: Item.Bottom
                scale: trayPopup.visible ? 1.0 : 0.88
                opacity: trayPopup.visible ? 1.0 : 0.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 260
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.4
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                // Absorb clicks inside the rounded box without closing the tray popout
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onPressed: function(mouse) {
                        mouse.accepted = true
                    }
                }

                Row {
                    id: trayIconsRow
                    anchors.centerIn: parent
                    spacing: 10

                    Repeater {
                        model: SystemTray.items

                        delegate: Item {
                            id: trayItemDelegate
                            required property SystemTrayItem modelData

                            readonly property string appName: {
                                const t = trayItemDelegate.modelData.tooltipTitle
                                const title = trayItemDelegate.modelData.title
                                return (t && t.length > 0) ? t : ((title && title.length > 0) ? title : "App")
                            }

                            width: 30
                            height: 30
                            scale: itemMouse.pressed ? 0.88 : (itemMouse.containsMouse ? 1.15 : 1.0)

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 200
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 1.8
                                }
                            }

                            Rectangle {
                                anchors.fill: parent
                                radius: 8
                                color: (itemMouse.containsMouse || trayRoot.activeMenuItem === trayItemDelegate.modelData)
                                    ? Colors.surface_container_low
                                    : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 150
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            IconImage {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                source: trayItemDelegate.modelData.icon
                                asynchronous: true
                            }

                            Rectangle {
                                visible: itemMouse.containsMouse && trayRoot.activeMenuItem === null
                                anchors.bottom: parent.top
                                anchors.bottomMargin: 12
                                anchors.horizontalCenter: parent.horizontalCenter
                                implicitWidth: tooltipText.implicitWidth + 14
                                implicitHeight: tooltipText.implicitHeight + 8
                                radius: 8
                                color: Colors.surface_container_lowest
                                border.width: 0
                                z: 20

                                Text {
                                    id: tooltipText
                                    anchors.centerIn: parent
                                    text: trayItemDelegate.appName
                                    font.family: "Google Sans Flex"
                                    font.pixelSize: 11
                                    color: Colors.on_surface
                                }
                            }

                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton

                                onClicked: function(mouse) {
                                    if (mouse.button === Qt.LeftButton) {
                                        trayRoot.closeAllPopouts()
                                        trayItemDelegate.modelData.activate()
                                    } else if (mouse.button === Qt.RightButton && trayItemDelegate.modelData.hasMenu) {
                                        if (trayRoot.activeMenuItem === trayItemDelegate.modelData) {
                                            trayRoot.closeMenuOnly()
                                        } else {
                                            trayRoot.activeMenuAnchor = trayItemDelegate
                                            trayRoot.activeMenuItem = trayItemDelegate.modelData
                                        }
                                    }
                                }
                            }
                        }
                    }
                        Text {
                            visible: trayRoot.realItemCount === 0
                            text: "No Tray Items"
                            color: Colors.text ?? "#f1dfd9"
                            font.family: "Google Sans Flex"
                            font.pixelSize: 13
                            verticalAlignment: Text.AlignVCenter
                        }
                }
            }
        }
    }

    // Custom Waybar-style right-click context menu popout
    PopupWindow {
        id: trayMenuPopup
        visible: trayRoot.expanded && trayRoot.activeMenuItem !== null && trayMenuOpener.children.values.length > 0
        color: "transparent"


        anchor.item: trayRoot.activeMenuAnchor ? trayRoot.activeMenuAnchor : trayRoot
        anchor.rect.x: trayRoot.activeMenuAnchor ? trayRoot.activeMenuAnchor.width / 2 : trayRoot.width / 2
        anchor.rect.y: -14
        anchor.edges: Edges.Top
        anchor.gravity: Edges.Top

        implicitWidth: menuBox.implicitWidth + 24
        implicitHeight: menuBox.implicitHeight + 24

        onVisibleChanged: {
            if (visible) {
                menuBackdropScope.forceActiveFocus()
            }
        }

        FocusScope {
            id: menuBackdropScope
            anchors.fill: parent
            focus: true

            Keys.onEscapePressed: function(event) {
                event.accepted = true
                trayRoot.closeMenuOnly()
                if (trayPopup.visible) popupBackdropScope.forceActiveFocus()
            }

            // Clicking outside the app options menu closes the app options first
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: function(mouse) {
                    trayRoot.closeMenuOnly()
                }
            }

            Rectangle {
                id: menuBox
                anchors.centerIn: parent
                implicitWidth: Math.max(menuColumn.implicitWidth + 16, 160)
                implicitHeight: menuColumn.implicitHeight + 16
                radius: 14
                color: Colors.surface_container_lowest
                border.width: 0

                transformOrigin: Item.Bottom
                scale: trayMenuPopup.visible ? 1.0 : 0.90
                opacity: trayMenuPopup.visible ? 1.0 : 0.0

                Behavior on scale {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.3
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onPressed: function(mouse) {
                        mouse.accepted = true
                    }
                }

                Column {
                    id: menuColumn
                    anchors.centerIn: parent
                    spacing: 2

                    Repeater {
                        model: trayMenuOpener.children

                        delegate: Item {
                            id: entryDelegate
                            required property var modelData

                            readonly property bool isSeparator: entryDelegate.modelData.isSeparator === true
                            readonly property bool isEnabled: entryDelegate.modelData.enabled !== false

                            width: Math.max(menuColumn.width, 150)
                            height: isSeparator ? 9 : 30

                            Rectangle {
                                visible: entryDelegate.isSeparator
                                anchors.centerIn: parent
                                width: parent.width - 12
                                height: 1
                                color: Colors.surface_container_high
                            }

                            Rectangle {
                                visible: !entryDelegate.isSeparator
                                anchors.fill: parent
                                radius: 8
                                color: (entryMouse.containsMouse && entryDelegate.isEnabled)
                                    ? Colors.surface_container_low
                                    : "transparent"

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 120
                                        easing.type: Easing.OutCubic
                                    }
                                }

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    anchors.right: parent.right
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    IconImage {
                                        visible: entryDelegate.modelData.icon && entryDelegate.modelData.icon.toString().length > 0
                                        width: 14
                                        height: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        source: entryDelegate.modelData.icon
                                        asynchronous: true
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: entryDelegate.modelData.text || ""
                                        font.family: "Google Sans Flex"
                                        font.pixelSize: 12
                                        color: entryDelegate.isEnabled ? Colors.on_surface : Colors.on_surface_variant
                                        opacity: entryDelegate.isEnabled ? 1.0 : 0.5
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    id: entryMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: entryDelegate.isEnabled
                                    cursorShape: entryDelegate.isEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                                    onClicked: {
                                        entryDelegate.modelData.triggered()
                                        trayRoot.closeAllPopouts()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

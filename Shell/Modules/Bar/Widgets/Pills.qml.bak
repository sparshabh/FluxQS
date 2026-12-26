import QtQuick
import Quickshell.Io
import Quickshell.Services.SystemTray
import qs.Components.Animations
import qs.Components.Containers
import qs.Modules.Bar
import qs.Modules.Bar.Widgets.Left
import qs.Modules.Bar.Widgets.Center
import qs.Modules.Bar.Widgets.Right

Item {
    id: pillsRoot

    signal toggleDashboard()
    signal toggleOverview()

    readonly property int pillHeight: (typeof Variables !== "undefined" && Variables.pillHeight)
        ? Variables.pillHeight
        : 38

    implicitWidth: leftRow.implicitWidth + centerRow.implicitWidth + rightRow.implicitWidth
    implicitHeight: pillsRoot.pillHeight

    // Left group: [Hydrogen, Search, Overview, Window] pill
    Row {
        id: leftRow
        anchors {
            left: parent.left
            leftMargin: Positions.sectionSpacing
            verticalCenter: parent.verticalCenter
        }
        spacing: Positions.groupSpacing

        Pill {
            id: leftMainPill
            anchors.verticalCenter: parent.verticalCenter
            padding: Variables.pillPadding
            radius: Variables.pillRadius
            implicitWidth: leftItemsRow.implicitWidth + Variables.leftPillWidthExtra
            implicitHeight: pillsRoot.pillHeight
            height: pillsRoot.pillHeight
            color: Colors.surface_container_lowest
            border.width: 0
            border.color: "transparent"

            Behavior on color { CAnim {} }

            Row {
                id: leftItemsRow
                anchors.centerIn: parent
                spacing: Positions.leftGroupSpacing

                Item {
                    id: hydrogenHitArea
                    width: hydrogenWidget.implicitWidth + Positions.hydrogenHitAreaExtra
                    height: hydrogenWidget.implicitHeight + Positions.hydrogenHitAreaExtra
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: Variables.iconButtonRadius
                        color: hydrogenHover.containsMouse ? Colors.surface_container_low
                                                         : "transparent"

                        Behavior on color { CAnim {} }
                    }

                    Hydrogen {
                        id: hydrogenWidget
                        anchors.centerIn: parent
                    }

                    MouseArea {
                        id: hydrogenHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                    }
                }

                Search {
                    id: searchWidget
                    anchors.verticalCenter: parent.verticalCenter
                    height: 26
                    implicitHeight: 26
                    implicitWidth: Math.min(parent.width, 96)
                    pillRadius: Variables.searchRadius
                    onClicked: rofiLauncher.running = true
                }

                Item {
                    id: overviewHitArea
                    width: overviewWidget.implicitWidth + Positions.overviewHitAreaExtra
                    height: overviewWidget.implicitHeight + Positions.overviewHitAreaExtra
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: Variables.iconButtonRadius
                        color: overviewHover.containsMouse ? Colors.surface_container_low
                                                           : "transparent"

                        Behavior on color { CAnim {} }
                    }

                    Overview {
                        id: overviewWidget
                        anchors.centerIn: parent
                    }

                    MouseArea {
                        id: overviewHover
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pillsRoot.toggleOverview()
                    }
                }

                Window {
                    id: windowWidget
                    anchors.verticalCenter: parent.verticalCenter
                    height: Math.max(1, pillsRoot.pillHeight - Variables.pillPadding * 2)
                }
            }
        }
    }

    // Center group: [Clock, Weather, Workspaces] pill
    Row {
        id: centerRow
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.verticalCenter
        }
        spacing: Positions.groupSpacing

        Pill {
            id: centerPill
            anchors.verticalCenter: parent.verticalCenter
            padding: Variables.pillPadding
            radius: Variables.pillRadius
            implicitWidth: centerItemsRow.implicitWidth + Variables.pillPadding * 2
            implicitHeight: pillsRoot.pillHeight
            height: pillsRoot.pillHeight
            color: Colors.surface_container_lowest
            border.width: 0
            border.color: "transparent"

            Behavior on color { CAnim {} }

            Row {
                id: centerItemsRow
                anchors.centerIn: parent
                spacing: 0

                Item {
                    id: clockLeftSpacer
                    width: 4
                    height: 1
                }

                Clock {
                    id: clockWidget
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: Positions.clockWeatherSpacing; height: 1 }
                Weather {
                    id: weatherWidget
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item { width: Positions.clockWeatherSpacing; height: 1 }
                Workspaces {
                    id: workspacesWidget
                    anchors.verticalCenter: parent.verticalCenter
                    height: Math.max(1, pillsRoot.pillHeight - Variables.pillPadding * 2)
                }

                Media {
                    id: mediaPlayer
                    anchors.verticalCenter: parent.verticalCenter
                    height: Math.max(1, pillsRoot.pillHeight - Variables.pillPadding * 2)
                }
            }
        }
    }

    // Right group: Tools, Battery, [Media, Tray, Controls] pill
    Row {
        id: rightRow
        anchors {
            right: parent.right
            rightMargin: Positions.sectionSpacing
            verticalCenter: parent.verticalCenter
        }
        spacing: Positions.groupSpacing

        Tools {
            id: toolsWidget
            anchors.verticalCenter: parent.verticalCenter
            visible: false
            width: 0
            height: 0
        }
        Rectangle {
            id: controlsPill
            anchors.verticalCenter: parent.verticalCenter
            radius: Variables.pillRadius
            implicitWidth: Math.max(48, rightItemsRow.implicitWidth + Variables.pillPadding * 4)
            width: implicitWidth
            implicitHeight: pillsRoot.pillHeight
            height: pillsRoot.pillHeight
            color: Colors.surface_container_lowest
            border.width: 0
            border.color: "transparent"

            Behavior on color { CAnim {} }

            Row {
                id: rightItemsRow
                anchors.centerIn: parent
                spacing: Positions.groupSpacing


                Tray {
                    id: trayWidget
                    anchors.verticalCenter: parent.verticalCenter
                }

                Controls {
                    id: controlsWidget
                    anchors.verticalCenter: parent.verticalCenter
                    height: Math.max(1, pillsRoot.pillHeight - Variables.pillPadding * 2)
                }

                Battery {
                    id: batteryWidget
                    anchors.verticalCenter: parent.verticalCenter
                }

                Power {
                    id: powerWidget
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    Process {
        id: rofiLauncher
        command: ["rofi", "-show", "drun"]
        running: false
    }
}

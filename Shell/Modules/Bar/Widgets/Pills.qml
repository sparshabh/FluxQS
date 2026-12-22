import QtQuick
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

    readonly property int pillHeight: leftMainPill.implicitHeight

    implicitWidth: leftRow.implicitWidth + centerRow.implicitWidth + rightRow.implicitWidth
    implicitHeight: Math.max(leftRow.implicitHeight, centerRow.implicitHeight, rightRow.implicitHeight)

    // Left group: [Hydrogen, Search, Overview] pill + Window pill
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
            implicitHeight: leftItemsRow.implicitHeight + Variables.leftPillHeightExtra
            color: Colors.surface_container_lowest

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
                        onClicked: pillsRoot.toggleDashboard()
                    }
                }

                Search {
                    id: searchWidget
                    anchors.verticalCenter: parent.verticalCenter
                    pillRadius: Variables.searchRadius
                    onClicked: pillsRoot.toggleDashboard()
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
            }
        }

        Window {
            id: windowWidget
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: pillsRoot.pillHeight
        }
    }

    // Center group: [Media] pill + [Clock, Weather] pill + [Workspaces] pill
    Row {
        id: centerRow
        anchors {
            horizontalCenter: parent.horizontalCenter
            verticalCenter: parent.verticalCenter
        }
        spacing: Positions.groupSpacing

        Media {
            id: mediaPlayer
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: pillsRoot.pillHeight
        }

        Pill {
            id: clockWeatherPill
            anchors.verticalCenter: parent.verticalCenter
            padding: Variables.pillPadding
            radius: Variables.pillRadius
            implicitWidth: clockWeatherRow.implicitWidth + Variables.centerPillWidthExtra
            implicitHeight: pillsRoot.pillHeight
            color: Colors.surface_container_lowest
            border.width: 0

            Behavior on color { CAnim {} }

            Row {
                id: clockWeatherRow
                anchors.centerIn: parent
                spacing: Positions.clockWeatherSpacing

                Clock {
                    id: clockWidget
                    anchors.verticalCenter: parent.verticalCenter
                }

                Weather {
                    id: weatherWidget
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Workspaces {
            id: workspacesWidget
            anchors.verticalCenter: parent.verticalCenter
            implicitHeight: pillsRoot.pillHeight
        }
    }

    // Right group: Tray pill, Tools pill, Battery/Controls pill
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
        }

        Battery {
            id: batteryWidget
            anchors.verticalCenter: parent.verticalCenter
        }

        Controls {
            id: controlsWidget
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}

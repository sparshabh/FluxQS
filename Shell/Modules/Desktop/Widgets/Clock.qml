import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Components
import qs.Services
import qs.Modules.Desktop

Item {
    id: root

    implicitWidth: 292
    implicitHeight: 154
    width: implicitWidth
    height: implicitHeight

    property bool use24Hour: false

    readonly property var locSvc: (typeof Location !== "undefined") ? Location : null
    readonly property string cityLabel: {
        if (locSvc && locSvc.city) return String(locSvc.city)
        if (locSvc && locSvc.name) return String(locSvc.name)
        return "Bharatpur"
    }

    // Matugen / Colors.qml tokens with live animated transitions
    readonly property color cardColor: Colors.surface_container_lowest
    readonly property color textPrimary: Colors.on_surface
    readonly property color textSecondary: Colors.on_surface_variant
    readonly property color pillBg: Colors.surface_container_lowest
    readonly property color activePillBg: Colors.primary_container
    readonly property color activePillFg: Colors.on_primary_container

    SystemClock {
        id: sysClock
        precision: SystemClock.Minutes
    }

    readonly property date nowDate: (sysClock && sysClock.date) ? sysClock.date : new Date()

    readonly property string formattedTime: {
        const d = root.nowDate
        if (root.use24Hour) {
            return Qt.formatDateTime(d, "H:mm")
        }
        const h24 = d.getHours()
        const h12 = h24 % 12 === 0 ? 12 : h24 % 12
        const mm = String(d.getMinutes()).padStart(2, "0")
        const suffix = h24 >= 12 ? "pm" : "am"
        return `${h12}:${mm} ${suffix}`
    }

    readonly property string formattedDate: Qt.formatDate(root.nowDate, "dddd, MMMM d yyyy")

    // Subtle entrance & hover motion
    opacity: 0
    scale: 0.96
    Component.onCompleted: {
        opacity = 1
        scale = 1
    }

    Behavior on opacity {
        NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
    }
    Behavior on scale {
        NumberAnimation { duration: 320; easing.type: Easing.OutBack }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 26
        color: root.cardColor
        scale: hoverArea.containsMouse ? 1.015 : 1.0

        Behavior on color {
            ColorAnimation { duration: 350; easing.type: Easing.InOutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            id: hoverArea
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.topMargin: 16
            anchors.bottomMargin: 18
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 7

                Text {
                    text: "\u{e0c8}"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 18
                    color: root.textSecondary
                    Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutCubic } }
                }

                Text {
                    text: root.cityLabel
                    color: root.textSecondary
                    font.family: "Google Sans Flex"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                    Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutCubic } }
                }

                // Animated 12h / 24h segmented pill
                Item {
                    id: toggleTrack
                    implicitWidth: 86
                    implicitHeight: 28

                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: root.pillBg
                        Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutCubic } }
                    }

                    Rectangle {
                        id: activeThumb
                        y: 3
                        height: parent.height - 6
                        width: (parent.width - 6) / 2
                        x: root.use24Hour ? (3 + width) : 3
                        radius: height / 2
                        color: root.activePillBg

                        Behavior on x {
                            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 350; easing.type: Easing.InOutCubic }
                        }
                    }

                    Row {
                        anchors.fill: parent

                        Item {
                            width: parent.width / 2
                            height: parent.height
                            Text {
                                anchors.centerIn: parent
                                text: "12h"
                                font.family: "Google Sans Flex"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: !root.use24Hour ? root.activePillFg : root.textSecondary
                                Behavior on color { ColorAnimation { duration: 200 } }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.use24Hour = false
                            }
                        }

                        Item {
                            width: parent.width / 2
                            height: parent.height
                            Text {
                                anchors.centerIn: parent
                                text: "24h"
                                font.family: "Google Sans Flex"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: root.use24Hour ? root.activePillFg : root.textSecondary
                                Behavior on color { ColorAnimation { duration: 200 } }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.use24Hour = true
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                id: timeLabel
                Layout.alignment: Qt.AlignLeft
                text: root.formattedTime
                color: root.textPrimary
                font.family: "Google Sans Flex"
                font.pixelSize: 48
                font.weight: Font.DemiBold
                font.letterSpacing: -1.5
                font.features: ({ "tnum": 1 })
                Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutCubic } }
                Behavior on opacity { NumberAnimation { duration: 160 } }
            }

            Text {
                Layout.alignment: Qt.AlignLeft
                text: root.formattedDate
                color: root.textSecondary
                font.family: "Google Sans Flex"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                font.letterSpacing: -0.3
                Behavior on color { ColorAnimation { duration: 350; easing.type: Easing.InOutCubic } }
            }
        }
    }

        }

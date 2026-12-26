import QtQuick
import qs.Components
import qs.Services
import qs.Modules.Desktop as DesktopMod
import qs.Modules.Osd as OsdMod

Item {
    id: pill

    readonly property bool isBrightness: OSD.mode === "brightness"
    readonly property bool isMuted: !isBrightness && OSD.muted
    readonly property real fraction: isBrightness
        ? Math.max(0, Math.min(1, OSD.brightness))
        : (OSD.muted ? 0 : Math.max(0, Math.min(1, OSD.volume)))
    readonly property int valueNumber: Math.round(fraction * 100)
    readonly property string label: isBrightness ? "Brightness" : (isMuted ? "Muted" : "Volume")
    readonly property string iconLigature: {
        if (isBrightness)
            return "brightness_6"
        if (isMuted)
            return "volume_off"
        if (OSD.volume > 0.5)
            return "volume_up"
        if (OSD.volume > 0)
            return "volume_down"
        return "volume_mute"
    }
    readonly property string iconFontFamily: "Material Symbols Rounded"
    readonly property color accentColor: isMuted ? Colors.error : Colors.primary
    readonly property color surfaceColor: Qt.rgba(
        Colors.surface_container_lowest.r,
        Colors.surface_container_lowest.g,
        Colors.surface_container_lowest.b,
        0.95
    )
    readonly property color borderColor: Qt.rgba(
        Colors.outline_variant.r,
        Colors.outline_variant.g,
        Colors.outline_variant.b,
        0.24
    )
    readonly property string fontFamily: DesktopMod.Variables.fontFamily
        ? DesktopMod.Variables.fontFamily
        : "Google Sans Flex"

    readonly property int gapWidth: 10
    readonly property int endDotSize: 7

    implicitWidth: 256
    implicitHeight: 58
    width: implicitWidth
    height: implicitHeight

    readonly property bool active: OSD.visible || opacity > 0.001
    opacity: OSD.visible ? 1 : 0
    visible: active

    Behavior on opacity {
        NumberAnimation {
            duration: OsdMod.Variables.animMs
            easing.type: Easing.OutCubic
        }
    }

    transform: Translate {
        y: OSD.visible ? 0 : 14

        Behavior on y {
            NumberAnimation {
                duration: OsdMod.Variables.animMs
                easing.type: Easing.OutCubic
            }
        }
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: height / 2
        color: pill.surfaceColor
        border.width: 1
        border.color: pill.borderColor

        Row {
            id: layout
            anchors.fill: parent
            anchors.leftMargin: 18
            anchors.rightMargin: 18
            spacing: 14

            Text {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                horizontalAlignment: Text.AlignHCenter
                text: pill.iconLigature
                color: Colors.on_surface
                font.family: pill.iconFontFamily
                font.pixelSize: 26
            }

            Column {
                id: stack
                anchors.verticalCenter: parent.verticalCenter
                width: layout.width - icon.width - layout.spacing
                spacing: 6

                Item {
                    width: parent.width
                    height: 20

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: pill.label
                        color: Colors.on_surface
                        font.family: pill.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Normal
                        elide: Text.ElideRight
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(pill.valueNumber)
                        color: Colors.on_surface
                        font.family: pill.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Normal
                    }
                }

                Item {
                    id: sliderWrap
                    width: parent.width
                    height: 10

                    readonly property real usableWidth: Math.max(0, width - pill.endDotSize)
                    readonly property real activeEnd: usableWidth * pill.fraction
                    readonly property real rightStart: Math.min(usableWidth, activeEnd + pill.gapWidth)
                    readonly property real rightWidth: Math.max(0, usableWidth - rightStart)

                    Rectangle {
                        id: leftFill
                        anchors.verticalCenter: parent.verticalCenter
                        x: 0
                        width: pill.fraction <= 0.001 ? 0 : Math.max(6, sliderWrap.activeEnd)
                        height: 6
                        radius: 3
                        visible: width > 0
                        color: pill.accentColor

                        Behavior on width {
                            NumberAnimation {
                                duration: OsdMod.Variables.animMs
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Rectangle {
                        id: rightTrack
                        anchors.verticalCenter: parent.verticalCenter
                        x: sliderWrap.rightStart
                        width: sliderWrap.rightWidth
                        height: 6
                        radius: 3
                        visible: width > 0
                        color: Qt.rgba(pill.accentColor.r, pill.accentColor.g, pill.accentColor.b, 0.25)
                    }

                    Rectangle {
                        id: endDot
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        width: pill.endDotSize
                        height: pill.endDotSize
                        radius: pill.endDotSize / 2
                        color: pill.accentColor
                    }
                }
            }
        }
    }
}

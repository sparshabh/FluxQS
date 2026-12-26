import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris
import qs.Components.Animations
import qs.Components.Containers
import qs.Components.Controls
import qs.Components.Icons
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

Pill {
    id: mediaRoot

    readonly property var player: {
        const players = Mpris.players?.values ?? []
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && p.playbackState === MprisPlaybackState.Playing)
                return p
        }
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && (p.trackTitle || p.identity))
                return p
        }
        return players.length > 0 ? players[0] : null
    }

    readonly property bool isPlaying: player?.playbackState === MprisPlaybackState.Playing
    readonly property bool hasMedia: player !== null && Boolean(player.trackTitle || player.trackArtist || player.identity)
    readonly property string artUrl: player?.trackArtUrl ?? ""
    readonly property string trackTitle: player?.trackTitle || player?.identity || "No Media is Playing"

    // Mpris lengths/positions in Quickshell are typically in seconds or microseconds depending on version;
    // normalize values > 1e6 as microseconds to seconds.
    function toSeconds(val) {
        if (val === undefined || val === null || isNaN(val)) return 0
        const n = Number(val)
        if (n <= 0) return 0
        return n > 1e6 ? n / 1e6 : n
    }

    function formatTime(sec) {
        const total = Math.max(0, Math.floor(sec))
        const mins = Math.floor(total / 60)
        const secs = total % 60
        const mm = mins < 10 ? "0" + mins : String(mins)
        const ss = secs < 10 ? "0" + secs : String(secs)
        return mm + ":" + ss
    }

    readonly property real lengthSec: toSeconds(player?.length)
    property real positionSec: toSeconds(player?.position)

    readonly property string timestampText: {
        if (!mediaRoot.hasMedia) return "Idle"
        if (mediaRoot.lengthSec <= 0) return formatTime(mediaRoot.positionSec)
        return formatTime(mediaRoot.positionSec) + " / " + formatTime(mediaRoot.lengthSec)
    }

    readonly property int expandedWidth: Math.max(
        (typeof Variables !== "undefined" && Variables.mediaActiveWidth ? Variables.mediaActiveWidth : 240),
        270
    )
    readonly property int idleWidth: 176

    onPlayerChanged: positionSec = toSeconds(player?.position)

    Timer {
        interval: 1000
        repeat: true
        running: mediaRoot.hasMedia && mediaRoot.isPlaying
        onTriggered: {
            const livePos = mediaRoot.toSeconds(mediaRoot.player?.position)
            if (livePos > 0 && Math.abs(livePos - mediaRoot.positionSec) > 2) {
                mediaRoot.positionSec = livePos
            } else {
                mediaRoot.positionSec = mediaRoot.lengthSec > 0
                    ? Math.min(mediaRoot.lengthSec, mediaRoot.positionSec + 1)
                    : mediaRoot.positionSec + 1
            }
        }
    }

    visible: true
    padding: Variables.pillPadding
    radius: Variables.pillRadius
    color: Colors.surface_container_lowest
    border.width: 0
    clip: true
    implicitHeight: parent?.height ?? Variables.exclusiveZone
    implicitWidth: mediaRoot.hasMedia ? mediaRoot.expandedWidth : mediaRoot.idleWidth

    Behavior on color { CAnim {} }
    Behavior on implicitWidth {
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    Row {
        id: mainRow
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: Positions.mediaControlsRightMargin
        spacing: 10

        // Rounded-square album art (Serpentinum-style)
        Item {
            id: artContainer
            width: Variables.mediaArtSize
            height: Variables.mediaArtSize
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: artMaskSource
                anchors.fill: parent
                radius: 6
                color: "white"
                visible: false
                layer.enabled: true
            }

            Rectangle {
                id: artFallback
                anchors.fill: parent
                radius: 6
                color: Colors.surface_container_highest
                visible: !mediaRoot.hasMedia || !coverArtMasked.visible

                Icon {
                    anchors.centerIn: parent
                    name: "music_note"
                    size: Variables.mediaArtIconSize
                    color: Colors.on_surface_variant
                }
            }

            Image {
                id: rawArtImage
                anchors.fill: parent
                source: mediaRoot.hasMedia ? mediaRoot.artUrl : ""
                sourceSize: Qt.size(Variables.mediaArtSize * 2, Variables.mediaArtSize * 2)
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                id: coverArtMasked
                anchors.fill: parent
                source: rawArtImage
                maskEnabled: true
                maskSource: artMaskSource
                maskThresholdMin: 0.5
                maskSpreadAtMin: 0.25
                visible: mediaRoot.hasMedia && rawArtImage.status === Image.Ready && mediaRoot.artUrl.length > 0
            }
        }

        // Title + Timestamp stack
        Column {
            id: metaColumn
            width: mediaRoot.hasMedia
                ? Math.max(40, parent.width - artContainer.width - controlsRow.width - parent.spacing * 2)
                : Math.max(40, parent.width - artContainer.width - parent.spacing)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                id: titleLabel
                width: parent.width
                text: mediaRoot.trackTitle
                color: mediaRoot.hasMedia ? Colors.on_surface : Colors.on_surface_variant
                font.family: "Google Sans Flex"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                id: timeLabel
                width: parent.width
                visible: mediaRoot.hasMedia
                text: mediaRoot.timestampText
                color: Colors.on_surface_variant
                font.family: "Google Sans Flex"
                font.pixelSize: 10
                font.features: { "tnum": 1 }
                elide: Text.ElideRight
            }
        }

        // Transport controls: Previous, Play/Pause, Next
        Row {
            id: controlsRow
            visible: mediaRoot.hasMedia
            anchors.verticalCenter: parent.verticalCenter
            spacing: Positions.mediaControlsSpacing

            Item {
                width: Variables.mediaSideButtonSize
                height: Variables.mediaSideButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaSideButtonRadius
                    color: prevArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: "skip_previous"
                    size: Variables.mediaControlIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.previous()
                }
            }

            Item {
                width: Variables.mediaPlayButtonSize
                height: Variables.mediaPlayButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaPlayButtonRadius
                    color: playArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: mediaRoot.isPlaying ? "pause" : "play_arrow"
                    size: Variables.mediaPlayIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.togglePlaying()
                }
            }

            Item {
                width: Variables.mediaSideButtonSize
                height: Variables.mediaSideButtonSize
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: Variables.mediaSideButtonRadius
                    color: nextArea.containsMouse ? Colors.surface_container_high : "transparent"
                    Behavior on color { CAnim {} }
                }

                Icon {
                    anchors.centerIn: parent
                    name: "skip_next"
                    size: Variables.mediaControlIconSize
                    color: Colors.on_surface
                }

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: mediaRoot.player?.next()
                }
            }
        }
    }
}

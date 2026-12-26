import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.Components
import qs.Modules.Desktop

Item {
    id: root
    property string userName: Quickshell.env("USER") || "pc"
    property string profileName: userName
    readonly property string settingsDir: Quickshell.env("HOME") + "/.config/Hydrogen/Settings"
    readonly property string profilePath: settingsDir + "/UserProfile.json"

    property string activeAvatar: "file://" + settingsDir + "/qs_avatar_rounded.png"

    implicitWidth: 326
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight

    FileView {
        id: profileReader
        path: root.profilePath
        watchChanges: true
        onLoaded: root.applyProfile(text())
        onLoadFailed: {}
    }

    function toFileUri(value) {
        const s = String(value || "").trim()
        if (!s) return ""
        if (s.startsWith("file://")) return s
        return "file://" + s
    }

    function applyProfile(rawText) {
        if (!rawText || !rawText.trim()) return
        try {
            const data = JSON.parse(rawText)
            const name = data && data.user && data.user.name ? String(data.user.name).trim() : ""
            if (name.length > 0 && root.profileName !== name) {
                root.profileName = name
            }
            if (data && data.user && data.user.avatar) {
                const uri = root.toFileUri(data.user.avatar)
                if (uri && root.activeAvatar !== uri) {
                    root.activeAvatar = uri
                }
            }
        } catch (e) {
            console.warn("Greeting.qml: failed to parse UserProfile.json:", e)
        }
    }

    function computeGreeting() {
        const h = new Date().getHours()
        if (h < 12) return "Good Morning"
        if (h < 17) return "Good Afternoon"
        if (h < 21) return "Good Evening"
        return "Good Night"
    }

    property string greeting: computeGreeting()
    property string dateLabel: "Today • " + Qt.formatDate(new Date(), "dddd d MMM")

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: false
        onTriggered: {
            root.greeting = root.computeGreeting()
            root.dateLabel = "Today • " + Qt.formatDate(new Date(), "dddd d MMM")
        }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 30
        color: Colors.surface_container_lowest

        Row {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 18

            Item {
                id: avatarFrame
                width: parent.height
                height: parent.height

                Rectangle {
                    anchors.fill: parent
                    radius: 22
                    color: Colors.surface_container_high
                }

                Image {
                    id: avatarSourceImg
                    anchors.fill: parent
                    source: root.activeAvatar
                    sourceSize.width: Math.max(1, Math.round(width))
                    sourceSize.height: Math.max(1, Math.round(height))
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    cache: false
                    asynchronous: true
                    opacity: 0
                    onStatusChanged: {
                        if (status === Image.Error) {
                            console.warn("Greeting.qml: failed to load avatar:", source)
                        }
                    }
                }

                Rectangle {
                    id: avatarMask
                    anchors.fill: parent
                    radius: 22
                    color: "white"
                    opacity: 0
                    layer.enabled: true
                    layer.smooth: true
                }

                MultiEffect {
                    anchors.fill: parent
                    source: avatarSourceImg
                    visible: avatarSourceImg.status === Image.Ready
                    maskEnabled: true
                    maskSource: avatarMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 0.0
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 2
                spacing: 3

                Text {
                    text: "Hi, " + root.profileName + "!"
                    color: Colors.on_surface
                    font.family: Variables.fontFamily
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                    font.letterSpacing: -0.3
                }

                Text {
                    text: root.greeting
                    color: Colors.on_surface_variant
                    font.family: Variables.fontFamily
                    font.pixelSize: 17
                    font.weight: Font.Medium
                    font.letterSpacing: -0.2
                }

                Text {
                    text: root.dateLabel
                    color: Colors.outline
                    font.family: Variables.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Normal
                }
            }
        }
    }
}

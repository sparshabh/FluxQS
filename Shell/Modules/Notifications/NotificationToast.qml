import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Components
import qs.Services

Rectangle {
id: root

property var notifData: null
property int timeoutMs: 4000
property real progress: 1.0
property int minHeight: 88
property int maxHeight: 420
property int slideDistance: 84
    signal dismissed()
    property bool _closing: false

    function requestDismiss() {
        if (_closing) return
        _closing = true
        timeoutAnim.stop()
        enterAnim.stop()
        exitAnim.start()
    }
readonly property string notifId: notifData && notifData.id !== undefined ? String(notifData.id) : ""
readonly property string appName: notifData && notifData.appName ? String(notifData.appName) : "System"
readonly property string summary: notifData && notifData.summary ? String(notifData.summary) : "Notification"
readonly property string body: notifData && notifData.body ? String(notifData.body) : ""
readonly property bool isUrgent: Boolean(notifData && notifData.urgent)
readonly property string _rawAppIcon: notifData && notifData.appIcon ? String(notifData.appIcon) : ""

readonly property string resolvedAppIcon: {
    const raw = _rawAppIcon.trim()
    if (raw !== "") {
        if (raw.startsWith("file://")) return raw
        if (raw.startsWith("/")) return "file://" + raw
        if (typeof Quickshell !== "undefined" && Quickshell.iconPath) {
            const themed = String(Quickshell.iconPath(raw, true) || "")
            if (themed !== "") return themed.startsWith("/") ? "file://" + themed : themed
        }
    }
    if (appName.toLowerCase() === "hydrogen") {
        return "file://" + Quickshell.env("HOME") + "/.config/quickshell/Assets/Custom/hydrogen.svg"
    }
    return ""
}

readonly property var notifActions: {
    if (notifData && notifData.actionsJson) {
        try {
            const parsed = JSON.parse(String(notifData.actionsJson))
            if (Array.isArray(parsed) && parsed.length > 0) return parsed
        } catch (e) {}
    }
    return (notifId && typeof Notifications !== "undefined" && Notifications.actionsFor)
        ? Notifications.actionsFor(notifId)
        : []
}

readonly property string displayBody: body !== "" ? body : appName
readonly property int maxBodyLines: displayBody.length > 260 ? 10 : (displayBody.length > 120 ? 6 : 3)
readonly property string notifKey: notifId + "|" + appName + "|" + summary + "|" + body + "|" + isUrgent
property string _lastKey: ""

width: 500
implicitWidth: 500
implicitHeight: Math.max(minHeight, Math.min(maxHeight, mainColumn.implicitHeight + 34))
height: implicitHeight
radius: 28
color: Colors.surface_container_lowest
border.width: isUrgent ? 2 : 1
border.color: isUrgent ? Colors.error : Colors.outline_variant
clip: false

opacity: 0
transform: Translate {
    id: slideTransform
    x: root.slideDistance
}

function playEnterAnim() {
    enterAnim.stop()
    slideTransform.x = root.slideDistance
    root.opacity = 0
    enterAnim.start()
}

function restartTimeout() {
    timeoutAnim.stop()
    root.progress = 1.0
    timeoutAnim.duration = Math.max(250, root.timeoutMs)
    if (root.visible) {
        timeoutAnim.start()
    }
}

Component.onCompleted: {
    _lastKey = notifKey
    playEnterAnim()
    restartTimeout()
}

onNotifKeyChanged: {
    if (notifKey !== _lastKey) {
        _lastKey = notifKey
        playEnterAnim()
        restartTimeout()
    }
}

onVisibleChanged: {
    if (!visible) {
        timeoutAnim.stop()
        enterAnim.stop()
        slideTransform.x = root.slideDistance
        root.opacity = 0
    } else {
        playEnterAnim()
        restartTimeout()
    }
}

ParallelAnimation {
    id: enterAnim
    NumberAnimation {
        target: slideTransform
        property: "x"
        from: root.slideDistance
        to: 0
        duration: 340
        easing.type: Easing.OutQuint
    }
    NumberAnimation {
        target: root
        property: "opacity"
        from: 0
        to: 1
        duration: 240
        easing.type: Easing.OutCubic
    }
}    ParallelAnimation {
        id: exitAnim
        NumberAnimation {
            target: slideTransform
            property: "x"
            to: root.width + root.slideDistance
            duration: 300
            easing.type: Easing.InQuint
        }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 0
            duration: 220
            easing.type: Easing.InCubic
        }
        onFinished: {
            root._closing = false
            root.dismissed()
        }
    }



NumberAnimation {
    id: timeoutAnim
    target: root
    property: "progress"
    from: 1.0
    to: 0.0
    duration: root.timeoutMs
    easing.type: Easing.Linear
    onFinished: root.requestDismiss()
}

Column {
    id: mainColumn
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.leftMargin: 16
    anchors.rightMargin: 20
    anchors.topMargin: 14
    spacing: 10

    RowLayout {
        width: parent.width
        spacing: 12

        Rectangle {
            Layout.alignment: Qt.AlignTop
            width: 44
            height: 44
            radius: 22
            color: isUrgent
                ? Qt.rgba(Colors.error.r, Colors.error.g, Colors.error.b, 0.18)
                : Colors.surface_container_high
            clip: true

            Image {
                id: appIconImg
                anchors.fill: parent
                anchors.margins: 6
                source: root.resolvedAppIcon
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                smooth: true
                visible: status === Image.Ready
                onStatusChanged: {
                    if (status === Image.Error && source.toString() !== "") {
                        console.warn("NotificationToast icon failed:", source, "app:", root.appName)
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: !appIconImg.visible
                text: appName && appName !== "System" ? appName.charAt(0).toUpperCase() : "\ue7f4"
                color: isUrgent ? Colors.error : Colors.on_surface_variant
                font.family: (appName && appName !== "System") ? "Google Sans Flex" : "Material Symbols Rounded"
                font.pixelSize: (appName && appName !== "System") ? 18 : 22
                font.weight: Font.Medium
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: root.summary
                    color: isUrgent ? Colors.error : Colors.on_surface
                    font.family: "Google Sans Flex"
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: "Now"
                    color: Colors.on_surface_variant
                    font.family: "Google Sans Flex"
                    font.pixelSize: 13
                }
            }

            Text {
                text: root.displayBody
                color: Colors.on_surface_variant
                font.family: "Google Sans Flex"
                font.pixelSize: 14
                maximumLineCount: root.maxBodyLines
                wrapMode: Text.WrapAnywhere
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
    }

    Flow {
        id: actionRow
        visible: root.notifActions && root.notifActions.length > 0
        width: parent.width
        leftPadding: 56
        spacing: 6

        Repeater {
            model: root.notifActions
            delegate: Rectangle {
                required property var modelData
                readonly property string actionKey: String(modelData.key ?? modelData.identifier ?? "")
                readonly property string actionLabel: String(modelData.text ?? actionKey ?? "Action")
                height: 28
                radius: 10
                width: actionLabelText.implicitWidth + 20
                color: actionArea.containsMouse
                    ? Qt.rgba(Colors.primary.r, Colors.primary.g, Colors.primary.b, 0.28)
                    : Colors.surface_container_high
                border.width: 1
                border.color: Colors.outline_variant

                Text {
                    id: actionLabelText
                    anchors.centerIn: parent
                    text: actionLabel
                    color: Colors.on_surface
                    font.family: "Google Sans Flex"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }

                MouseArea {
                    id: actionArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (typeof Notifications !== "undefined" && Notifications.invokeAction) {
                            Notifications.invokeAction(root.notifId, actionKey)
                        }
                        root.requestDismiss()
                    }
                }
            }
        }
    }
}

Rectangle {
    id: timeoutBar
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.leftMargin: 24
    anchors.rightMargin: 24
    anchors.bottomMargin: 10
    height: 4
    radius: 2
    color: Colors.surface_container_high

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        radius: 2
        width: parent.width * Math.max(0, Math.min(1, root.progress))
        color: isUrgent ? Colors.error : Colors.primary
    }
}
}

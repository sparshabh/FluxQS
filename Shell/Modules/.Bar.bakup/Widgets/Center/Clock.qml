import QtQuick
import qs.Services as Services
import qs.Settings.User as UserSettings
import qs.Components.Controls
import qs.Components.Icons
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

Row {
    id: root

    property date now: new Date()

    spacing: Positions.clockSpacing

    readonly property bool is12Hour: /[aA][pP]/.test(UserSettings.Clock.timeFormat)

    readonly property string timeDisplay: {
        let fmt = UserSettings.Clock.timeFormat
        if (!UserSettings.Clock.showSeconds)
            fmt = fmt.replace(":ss", "")
        let text = Qt.formatDateTime(root.now, fmt)
        if (root.is12Hour)
            text = text.replace(/\s*(AM|PM)$/i, "")
        return text
    }

    readonly property string periodDisplay: root.is12Hour
        ? Qt.formatDateTime(root.now, "AP")
        : ""

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        name: Services.Icons.clock
        size: UserSettings.Appearance.fontSize + 3
        color: Colors.primary
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.timeDisplay
        font.family: UserSettings.Appearance.fontFamily
        font.weight: UserSettings.Appearance.fontWeightDemiBold
        font.pixelSize: UserSettings.Appearance.fontSize + 1
        color: Colors.on_surface
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.is12Hour
        text: root.periodDisplay
        font.family: UserSettings.Appearance.fontFamily
        font.weight: UserSettings.Appearance.fontWeightDemiBold
        font.pixelSize: UserSettings.Appearance.fontSizeSmall
        color: Colors.on_surface_variant
        anchors.verticalCenterOffset: 1
    }

    Timer {
        interval: UserSettings.Clock.tickInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }
}

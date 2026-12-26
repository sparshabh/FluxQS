import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Modules.Desktop
import qs.Modules.Desktop.Widgets as DesktopWidgets

PanelWindow {
    id: desktopWidgetsRoot
    visible: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    aboveWindows: false
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "quickshell-desktop-widgets"

    readonly property int topGap: 100
    readonly property int sideGap: 20
    readonly property int widgetSpacing: 20

    Column {
        id: widgetColumn
        x: desktopWidgetsRoot.sideGap
        y: desktopWidgetsRoot.topGap
        spacing: desktopWidgetsRoot.widgetSpacing
        enabled: true

        DesktopWidgets.Greeting {
            id: greetingWidget
            x: 0
            y: 0
        }

        DesktopWidgets.Clock {
            id: clockWidget
            x: 0
            y: 0
        }

        DesktopWidgets.Weather {
            id: weatherWidget
            x: 0
            y: 0
        }

        DesktopWidgets.Calendar {
            id: calendarWidget
            x: 0
            y: 0
        }
    }
}

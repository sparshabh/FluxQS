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

    readonly property int edgeMargin: 50
    readonly property int widgetSpacing: 20

    // Left column, anchored to the bottom-left corner.
    DesktopWidgets.Calendar {
        id: calendarWidget
        x: desktopWidgetsRoot.edgeMargin
        y: Math.max(desktopWidgetsRoot.edgeMargin, desktopWidgetsRoot.height - desktopWidgetsRoot.edgeMargin - height)
    }

    DesktopWidgets.Greeting {
        id: greetingWidget
        x: desktopWidgetsRoot.edgeMargin
        y: Math.max(desktopWidgetsRoot.edgeMargin, calendarWidget.y - desktopWidgetsRoot.widgetSpacing - height)
    }

    // Right column, anchored to the bottom-right corner.
    DesktopWidgets.Weather {
        id: weatherWidget
        x: Math.max(desktopWidgetsRoot.edgeMargin, desktopWidgetsRoot.width - desktopWidgetsRoot.edgeMargin - width)
        y: Math.max(desktopWidgetsRoot.edgeMargin, desktopWidgetsRoot.height - desktopWidgetsRoot.edgeMargin - height)
    }

    DesktopWidgets.Clock {
        id: clockWidget
        x: Math.max(desktopWidgetsRoot.edgeMargin, desktopWidgetsRoot.width - desktopWidgetsRoot.edgeMargin - width)
        y: Math.max(desktopWidgetsRoot.edgeMargin, weatherWidget.y - desktopWidgetsRoot.widgetSpacing - height)
    }
}

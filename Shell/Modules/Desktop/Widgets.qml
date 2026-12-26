import QtQuick
import Quickshell
import Quickshell.Io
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
    readonly property int defaultGreetingHeight: 132
    readonly property int defaultClockHeight: 154
    readonly property int defaultWeatherHeight: 168
    readonly property string positionsPath: Quickshell.shellDir + "/Modules/Desktop/WidgetPositions.json"

    property var savedPositions: null
    property bool positionsApplied: false
    property string lastSavedJson: ""

    function clampX(item, value) {
        return Math.max(0, Math.min(Math.max(0, desktopWidgetsRoot.width - item.width), value))
    }

    function clampY(item, value) {
        return Math.max(0, Math.min(Math.max(0, desktopWidgetsRoot.height - item.height), value))
    }

    function applyOne(item, pos) {
        if (!pos || typeof pos.x !== "number" || typeof pos.y !== "number")
            return
        item.x = clampX(item, pos.x)
        item.y = clampY(item, pos.y)
    }

    function tryApplyPositions() {
        if (positionsApplied || !savedPositions)
            return
        if (desktopWidgetsRoot.width <= 1 || desktopWidgetsRoot.height <= 1)
            return
        applyOne(greetingDrag, savedPositions.greeting)
        applyOne(clockDrag, savedPositions.clock)
        applyOne(weatherDrag, savedPositions.weather)
        applyOne(calendarDrag, savedPositions.calendar)
        positionsApplied = true
    }

    onWidthChanged: tryApplyPositions()
    onHeightChanged: tryApplyPositions()

    FileView {
        id: positionsReader
        path: desktopWidgetsRoot.positionsPath
        watchChanges: false
        onLoaded: {
            try {
                const parsed = JSON.parse(text())
                if (parsed && typeof parsed === "object")
                    desktopWidgetsRoot.savedPositions = parsed
            } catch (e) {}
            desktopWidgetsRoot.tryApplyPositions()
        }
        onLoadFailed: {}
    }

    Process {
        id: savePositionsProc
    }

    function savePositions() {
        const payload = JSON.stringify({
            greeting: { x: Math.round(greetingDrag.x), y: Math.round(greetingDrag.y) },
            clock: { x: Math.round(clockDrag.x), y: Math.round(clockDrag.y) },
            weather: { x: Math.round(weatherDrag.x), y: Math.round(weatherDrag.y) },
            calendar: { x: Math.round(calendarDrag.x), y: Math.round(calendarDrag.y) }
        })
        if (payload === lastSavedJson)
            return
        lastSavedJson = payload
        savePositionsProc.command = [
            "python3", "-c",
            "import os,sys; p=sys.argv[1]; os.makedirs(os.path.dirname(p), exist_ok=True); open(p,'w').write(sys.argv[2])",
            positionsPath, payload
        ]
        savePositionsProc.running = false
        savePositionsProc.running = true
    }

    // Right-click and drag any widget to reposition it. Left-click interactions
    // inside the widgets still work because these areas only accept the right button.
    MouseArea {
        id: greetingDrag
        x: desktopWidgetsRoot.sideGap
        y: desktopWidgetsRoot.topGap
        width: greetingWidget.width
        height: greetingWidget.height
        z: drag.active ? 10 : 0

        acceptedButtons: Qt.RightButton
        hoverEnabled: true
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true

        drag.target: greetingDrag
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.maximumX: Math.max(0, desktopWidgetsRoot.width - width)
        drag.minimumY: 0
        drag.maximumY: Math.max(0, desktopWidgetsRoot.height - height)

        onReleased: desktopWidgetsRoot.savePositions()
        onCanceled: desktopWidgetsRoot.savePositions()

        DesktopWidgets.Greeting {
            id: greetingWidget
            x: 0
            y: 0
        }
    }

    MouseArea {
        id: clockDrag
        x: desktopWidgetsRoot.sideGap
        y: desktopWidgetsRoot.topGap + desktopWidgetsRoot.defaultGreetingHeight + desktopWidgetsRoot.widgetSpacing
        width: clockWidget.width
        height: clockWidget.height
        z: drag.active ? 10 : 0

        acceptedButtons: Qt.RightButton
        hoverEnabled: true
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true

        drag.target: clockDrag
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.maximumX: Math.max(0, desktopWidgetsRoot.width - width)
        drag.minimumY: 0
        drag.maximumY: Math.max(0, desktopWidgetsRoot.height - height)

        onReleased: desktopWidgetsRoot.savePositions()
        onCanceled: desktopWidgetsRoot.savePositions()

        DesktopWidgets.Clock {
            id: clockWidget
            x: 0
            y: 0
        }
    }

    MouseArea {
        id: weatherDrag
        x: desktopWidgetsRoot.sideGap
        y: desktopWidgetsRoot.topGap + desktopWidgetsRoot.defaultGreetingHeight + desktopWidgetsRoot.defaultClockHeight + desktopWidgetsRoot.widgetSpacing * 2
        width: weatherWidget.width
        height: weatherWidget.height
        z: drag.active ? 10 : 0

        acceptedButtons: Qt.RightButton
        hoverEnabled: true
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true

        drag.target: weatherDrag
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.maximumX: Math.max(0, desktopWidgetsRoot.width - width)
        drag.minimumY: 0
        drag.maximumY: Math.max(0, desktopWidgetsRoot.height - height)

        onReleased: desktopWidgetsRoot.savePositions()
        onCanceled: desktopWidgetsRoot.savePositions()

        DesktopWidgets.Weather {
            id: weatherWidget
            x: 0
            y: 0
        }
    }

    MouseArea {
        id: calendarDrag
        x: desktopWidgetsRoot.sideGap
        y: desktopWidgetsRoot.topGap + desktopWidgetsRoot.defaultGreetingHeight + desktopWidgetsRoot.defaultClockHeight + desktopWidgetsRoot.defaultWeatherHeight + desktopWidgetsRoot.widgetSpacing * 3
        width: calendarWidget.width
        height: calendarWidget.height
        z: drag.active ? 10 : 0

        acceptedButtons: Qt.RightButton
        hoverEnabled: true
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        preventStealing: true

        drag.target: calendarDrag
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.maximumX: Math.max(0, desktopWidgetsRoot.width - width)
        drag.minimumY: 0
        drag.maximumY: Math.max(0, desktopWidgetsRoot.height - height)

        onReleased: desktopWidgetsRoot.savePositions()
        onCanceled: desktopWidgetsRoot.savePositions()

        DesktopWidgets.Calendar {
            id: calendarWidget
            x: 0
            y: 0
        }
    }
}

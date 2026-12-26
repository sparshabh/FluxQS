import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Components
import qs.Services

Scope {
    id: launcherScope

    property bool isOpen: false
    property real cardOpacity: 0.0
    property real cardScale: 0.96
    property bool showFavouritesView: false

    function open() { isOpen = true }
    function close() { isOpen = false }
    function toggle() { isOpen = !isOpen }

    GlobalShortcut {
        name: "launcher"
        description: "Toggle App Launcher"
        onPressed: launcherScope.toggle()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            readonly property bool isActiveScreen: modelData.name === ((Hyprland.focusedMonitor && Hyprland.focusedMonitor.name) ? Hyprland.focusedMonitor.name : modelData.name)

            property string query: ""
            property int selectedIndex: 0
            property var allApps: []
            property var pinnedNames: []

            // Sizing matched to the reference layout
            readonly property int cardWidth: 480
            readonly property int rowHeight: 46
            readonly property int maxRows: 9
            readonly property int iconSize: 24

            // Palette: surface_container_lowest card, elevated search pill
            readonly property color cLowest: (Colors.surface_container_lowest !== undefined && Colors.surface_container_lowest !== null) ? Colors.surface_container_lowest : "#0b0b0c"
            readonly property color cSearch: (Colors.surface_container_high !== undefined && Colors.surface_container_high !== null) ? Colors.surface_container_high : "#1b1b1d"
            readonly property color cText: (Colors.on_surface !== undefined && Colors.on_surface !== null) ? Colors.on_surface : "#f3ecec"
            readonly property color cSubText: (Colors.on_surface_variant !== undefined && Colors.on_surface_variant !== null) ? Colors.on_surface_variant : "#b5aaaa"
            readonly property color cFocusOutline: (Colors.outline_variant !== undefined && Colors.outline_variant !== null) ? Colors.outline_variant : "#3d3d42"
            readonly property color cSelected: Qt.rgba(cSearch.r, cSearch.g, cSearch.b, 0.62)
            readonly property color cAccent: (Colors.primary !== undefined && Colors.primary !== null) ? Colors.primary : "#c3cd7b"

            readonly property var pinnedApps: {
                const out = []
                for (let i = 0; i < win.pinnedNames.length; i++) {
                    const target = String(win.pinnedNames[i] || "").trim().toLowerCase()
                    for (let j = 0; j < win.allApps.length; j++) {
                        const app = win.allApps[j]
                        if (app && String(app.name || "").trim().toLowerCase() === target) {
                            out.push(app)
                            break
                        }
                    }
                }
                return out
            }

            readonly property var filteredApps: {
                const q = win.query.trim().toLowerCase()
                if (q.length === 0) {
                    if (launcherScope.showFavouritesView) return win.pinnedApps
                    const pinned = win.pinnedApps
                    const pinnedLower = win.pinnedNames.map(n => String(n || "").trim().toLowerCase())
                    const rest = []
                    for (let i = 0; i < win.allApps.length; i++) {
                        const app = win.allApps[i]
                        if (!app) continue
                        if (pinnedLower.indexOf(String(app.name || "").trim().toLowerCase()) === -1) {
                            rest.push(app)
                        }
                    }
                    return pinned.concat(rest)
                }

                const source = launcherScope.showFavouritesView ? win.pinnedApps : win.allApps
                const out = []
                for (let i = 0; i < source.length; i++) {
                    const app = source[i]
                    if (!app) continue
                    const name = String(app.name || "").toLowerCase()
                    const comment = String(app.comment || "").toLowerCase()
                    if (name.indexOf(q) !== -1 || comment.indexOf(q) !== -1) out.push(app)
                }
                out.sort((a, b) => {
                    const aS = String(a.name || "").toLowerCase().indexOf(q) === 0 ? 0 : 1
                    const bS = String(b.name || "").toLowerCase().indexOf(q) === 0 ? 0 : 1
                    return aS - bS
                })
                return out
            }

            readonly property int visibleRows: Math.min(win.maxRows, win.filteredApps.length)
            readonly property int listHeight: visibleRows * win.rowHeight
            // Shrink/grow exactly with the visible rows so filtering never leaves a blank gap.
            readonly property int cardHeight: listHeight + 104

            function moveSelection(step) {
                if (win.filteredApps.length === 0) return
                const next = Math.max(0, Math.min(win.filteredApps.length - 1, win.selectedIndex + step))
                win.selectedIndex = next
                appList.positionViewAtIndex(next, ListView.Contain)
            }

            function activateSelection() {
                const item = win.filteredApps[win.selectedIndex]
                if (item) win.launchApp(item)
            }

            function togglePin(app) {
                if (!app || !app.name) return
                const list = win.pinnedNames.slice()
                const idx = list.indexOf(app.name)
                if (idx !== -1) list.splice(idx, 1)
                else list.push(app.name)
                win.pinnedNames = list
                savePinsProc.command = [
                    "python3", "-c",
                    "import json,os,sys; p=os.path.expanduser('~/.config/quickshell/Modules/Menus/AppLauncher/Favourites.json'); open(p,'w').write(json.dumps(json.loads(sys.argv[1]), indent=2))",
                    JSON.stringify(list)
                ]
                savePinsProc.running = true
            }

            Process { id: savePinsProc }

            Process {
                id: loadPinsProc
                command: ["python3", "-c", "import os; p=os.path.expanduser('~/.config/quickshell/Modules/Menus/AppLauncher/Favourites.json'); print(open(p).read() if os.path.exists(p) else '[]')"]
                running: true
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const arr = JSON.parse(this.text.trim())
                            if (Array.isArray(arr)) win.pinnedNames = arr
                        } catch (e) {}
                    }
                }
            }

            function syncApps() {
                loadPinsProc.running = false
                loadPinsProc.running = true
                desktopScanProc.running = false
                desktopScanProc.running = true
            }

            Process {
                id: desktopScanProc
                command: [
                    "python3", "-c",
                    "import glob, os, configparser, json\n" +
                    "dirs = ['/usr/share/applications', '/usr/local/share/applications', '/var/lib/flatpak/exports/share/applications', os.path.expanduser('~/.local/share/applications'), os.path.expanduser('~/.local/share/flatpak/exports/share/applications')]\n" +
                    "seen = {}\n" +
                    "for d in dirs:\n" +
                    "  for f in glob.glob(d + '/*.desktop'):\n" +
                    "    cp = configparser.ConfigParser(interpolation=None)\n" +
                    "    try:\n" +
                    "      cp.read(f, encoding='utf-8')\n" +
                    "      if 'Desktop Entry' not in cp: continue\n" +
                    "      e = cp['Desktop Entry']\n" +
                    "      if e.get('NoDisplay','').lower()=='true' or e.get('Hidden','').lower()=='true': continue\n" +
                    "      if e.get('Type','') != 'Application': continue\n" +
                    "      name = e.get('Name','').strip()\n" +
                    "      if not name: continue\n" +
                    "      exe = e.get('Exec','').replace('@@u','').replace('@@','').split('%')[0].strip()\n" +
                    "      seen[os.path.basename(f)] = {'name': name, 'comment': e.get('Comment', e.get('GenericName','')).strip(), 'icon': e.get('Icon','').strip(), 'exec': exe, 'terminal': e.get('Terminal','').lower()=='true'}\n" +
                    "    except Exception: pass\n" +
                    "print(json.dumps(sorted(seen.values(), key=lambda x: x['name'].lower())))"
                ]
                running: true
                stdout: StdioCollector {
                    onStreamFinished: {
                        try {
                            const parsed = JSON.parse(this.text.trim())
                            if (Array.isArray(parsed) && parsed.length > 0) win.allApps = parsed
                        } catch (e) {}
                    }
                }
            }

            Component.onCompleted: syncApps()

            function iconFor(app) {
                if (!app || !app.icon) return ""
                const p = Quickshell.iconPath(app.icon, true)
                if (!p) return ""
                const str = String(p)
                if (str.startsWith("/") || str.startsWith("file://") || str.startsWith("image://"))
                    return str.startsWith("/") ? ("file://" + str) : str
                return ""
            }

            function launchApp(app) {
                if (!app) return
                win.query = ""
                launcherScope.close()
                if (app.exec) {
                    if (app.terminal) Quickshell.execDetached(["sh", "-c", "kitty -e " + app.exec + " || foot " + app.exec])
                    else Quickshell.execDetached(["sh", "-c", app.exec + " &"])
                }
            }

            visible: (launcherScope.isOpen || card.opacity > 0.01) && isActiveScreen
            anchors { top: true; bottom: true; left: true; right: true }
            margins { top: 0; bottom: 0; left: 0; right: 0 }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell-launcher"
            WlrLayershell.keyboardFocus: launcherScope.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            Timer {
                id: focusTimer
                interval: 25
                repeat: false
                onTriggered: {
                    searchInput.text = win.query
                    searchInput.forceActiveFocus(Qt.PopupFocusReason)
                }
            }

            Connections {
                target: launcherScope
                function onIsOpenChanged() {
                    if (launcherScope.isOpen && win.isActiveScreen) {
                        win.syncApps()
                        win.query = ""
                        win.selectedIndex = 0
                        cardAnim.stop()
                        cardAnim.fromOpacity = card.opacity
                        cardAnim.toOpacity = 1.0
                        cardAnim.fromScale = card.scale
                        cardAnim.toScale = 1.0
                        cardAnim.fromY = cardTranslate.y
                        cardAnim.toY = 0
                        cardAnim.start()
                        focusTimer.restart()
                    } else {
                        cardAnim.stop()
                        cardAnim.fromOpacity = card.opacity
                        cardAnim.toOpacity = 0.0
                        cardAnim.fromScale = card.scale
                        cardAnim.toScale = 0.96
                        cardAnim.fromY = cardTranslate.y
                        cardAnim.toY = 14
                        cardAnim.start()
                        win.query = ""
                    }
                }
            }

            ParallelAnimation {
                id: cardAnim
                property real fromOpacity: 0.0
                property real toOpacity: 1.0
                property real fromScale: 0.96
                property real toScale: 1.0
                property real fromY: 14
                property real toY: 0

                NumberAnimation { target: card; property: "opacity"; from: cardAnim.fromOpacity; to: cardAnim.toOpacity; duration: 190; easing.type: Easing.OutCubic }
                NumberAnimation { target: card; property: "scale"; from: cardAnim.fromScale; to: cardAnim.toScale; duration: 230; easing.type: Easing.OutQuint }
                NumberAnimation { target: cardTranslate; property: "y"; from: cardAnim.fromY; to: cardAnim.toY; duration: 230; easing.type: Easing.OutQuint }
            }

            HyprlandFocusGrab {
                windows: [win]
                active: launcherScope.isOpen && isActiveScreen
            }

            MouseArea {
                anchors.fill: parent
                enabled: launcherScope.isOpen
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (!card.contains(card.mapFromItem(parent, mouse.x, mouse.y))) {
                        launcherScope.close()
                    }
                }
            }

            readonly property bool hasBarAnchor: IPC.launcherAnchorX >= 0 && IPC.launcherAnchorY >= 0

            Rectangle {
                id: card
                width: win.cardWidth
                height: win.cardHeight
                x: {
                    if (win.hasBarAnchor) {
                        const targetX = IPC.launcherAnchorX
                        return Math.max(8, Math.min(parent.width - width - 8, targetX))
                    }
                    return Math.round((parent.width - width) / 2)
                }
                y: {
                    if (win.hasBarAnchor) {
                        const targetY = IPC.launcherAnchorY + 12
                        return Math.max(8, Math.min(parent.height - height - 8, targetY))
                    }
                    return Math.round((parent.height - height) / 2)
                }
                radius: 18
                color: win.cLowest
                border.width: 1
                border.color: Qt.alpha(win.cFocusOutline, 0.35)
                clip: true

                Behavior on height {
                    NumberAnimation {
                        duration: 190
                        easing.type: Easing.OutCubic
                    }
                }

                opacity: launcherScope.cardOpacity
                scale: launcherScope.cardScale
                transform: Translate {
                    id: cardTranslate
                    y: 14
                }

                ColumnLayout {
                    anchors {
                        fill: parent
                        leftMargin: 12
                        rightMargin: 12
                        topMargin: 12
                        bottomMargin: 12
                    }
                    spacing: 10

                    // Search pill sits at the top of the card.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 10
                        color: win.cSearch

                        RowLayout {
                            anchors { fill: parent; leftMargin: 14; rightMargin: 12 }
                            spacing: 10

                            Text {
                                text: ""
                                color: win.cAccent
                                font.family: "Symbols Nerd Font"
                                font.pixelSize: 14
                                verticalAlignment: Text.AlignVCenter
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                focus: true
                                text: win.query
                                color: win.cText
                                font.family: "Google Sans Flex"
                                font.pixelSize: 14
                                clip: true
                                onTextEdited: {
                                    win.query = text
                                    win.selectedIndex = 0
                                }
                                Keys.onEscapePressed: launcherScope.close()
                                Keys.onDownPressed: win.moveSelection(1)
                                Keys.onUpPressed: win.moveSelection(-1)
                                Keys.onTabPressed: {
                                    launcherScope.showFavouritesView = !launcherScope.showFavouritesView
                                    win.selectedIndex = 0
                                }
                                Keys.onReturnPressed: win.activateSelection()
                                Keys.onEnterPressed: win.activateSelection()

                                Text {
                                    id: searchPlaceholder
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: searchInput.text.length === 0
                                    text: "Search applications..."
                                    color: win.cSubText
                                    font.family: "Google Sans Flex"
                                    font.pixelSize: 14
                                }
                            }
                        }
                    }

                    // Compact control hints sit directly below the search pill.
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 22
                        spacing: 16

                        RowLayout {
                            spacing: 5
                            Rectangle {
                                radius: 4
                                color: Qt.alpha(win.cSearch, 0.85)
                                implicitWidth: 26
                                implicitHeight: 18
                                Text { anchors.centerIn: parent; text: "↑↓"; color: win.cText; font.pixelSize: 10; font.family: "Noto Sans Mono" }
                            }
                            Text { text: "Navigate"; color: win.cSubText; font.pixelSize: 11; font.family: "Google Sans Flex" }
                        }

                        RowLayout {
                            spacing: 5
                            Rectangle {
                                radius: 4
                                color: Qt.alpha(win.cSearch, 0.85)
                                implicitWidth: 38
                                implicitHeight: 18
                                Text { anchors.centerIn: parent; text: "Enter"; color: win.cText; font.pixelSize: 10; font.family: "Noto Sans Mono" }
                            }
                            Text { text: "Open"; color: win.cSubText; font.pixelSize: 11; font.family: "Google Sans Flex" }
                        }

                        RowLayout {
                            spacing: 5
                            Rectangle {
                                radius: 4
                                color: Qt.alpha(win.cSearch, 0.85)
                                implicitWidth: 30
                                implicitHeight: 18
                                Text { anchors.centerIn: parent; text: "Tab"; color: win.cText; font.pixelSize: 10; font.family: "Noto Sans Mono" }
                            }
                            Text { text: "Switch View"; color: win.cSubText; font.pixelSize: 11; font.family: "Google Sans Flex" }
                        }
                    }

                    ListView {
                        id: appList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: win.filteredApps
                        spacing: 0
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: delegateRoot
                            required property var modelData
                            required property int index
                            readonly property bool selected: index === win.selectedIndex

                            width: appList.width
                            height: win.rowHeight
                            radius: 7
                            color: delegateRoot.selected ? win.cSelected : "transparent"

                            RowLayout {
                                anchors { fill: parent; leftMargin: 12; rightMargin: 14 }
                                spacing: 15

                                Item {
                                    Layout.preferredWidth: win.iconSize
                                    Layout.preferredHeight: win.iconSize
                                    Image {
                                        id: appIcon
                                        anchors.fill: parent
                                        source: win.iconFor(delegateRoot.modelData)
                                        sourceSize: Qt.size(win.iconSize, win.iconSize)
                                        smooth: true
                                        asynchronous: true
                                        visible: status === Image.Ready
                                    }
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: 6
                                        visible: appIcon.status !== Image.Ready
                                        color: win.cSearch
                                        Text {
                                            anchors.centerIn: parent
                                            text: (delegateRoot.modelData.name || "?").charAt(0).toUpperCase()
                                            color: win.cText
                                            font.family: "Google Sans Flex"
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text {
                                        Layout.fillWidth: true
                                        text: delegateRoot.modelData.name || "App"
                                        color: win.cText
                                        font.family: "Google Sans Flex"
                                        font.pixelSize: 14
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        visible: (delegateRoot.modelData.comment || "").length > 0
                                        text: delegateRoot.modelData.comment || ""
                                        color: win.cSubText
                                        font.family: "Google Sans Flex"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onEntered: {
                                    // Hover selection must not fight the scroll position.
                                    if (!appList.moving && !appList.flicking)
                                        win.selectedIndex = delegateRoot.index
                                }
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton) win.togglePin(delegateRoot.modelData)
                                    else win.launchApp(delegateRoot.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

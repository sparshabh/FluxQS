import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import qs.Services as Services

Scope {
    id: root
    signal dismiss()
    property int tab: 0
    property string query: ""
    property bool muted: false
    readonly property bool home: tab === 0 && !query
    readonly property bool hasRecent: history.recent.some(id => apps.some(a => a.id === id))
    readonly property var apps: Services.Apps.allEntries.slice().sort((a,b) => a.name.localeCompare(b.name))
    readonly property var favorites: [
        ["firefox", "zen-beta", "chromium", "google-chrome"],
        ["kitty", "com.mitchellh.ghostty", "Alacritty", "foot"],
        ["code", "codium", "dev.zed.Zed", "Helix"],
        ["org.gnome.Nautilus", "org.kde.dolphin", "thunar", "yazi"],
        ["spotify", "com.spotify.Client", "mpv"],
        ["discord", "vesktop", "com.discordapp.Discord"],
        ["org.kde.systemsettings", "org.gnome.Settings", "org.pulseaudio.pavucontrol"]
    ]
    readonly property var pinned: {
        const defaults = favorites.map(group => group.map(id => apps.find(a => a.id === id)).find(Boolean)).filter(Boolean)
        const ids = history.custom ? history.pins : defaults.map(a => a.id)
        return ids.map(id => apps.find(a => a.id === id)).filter(Boolean)
    }

    Settings {
        id: history
        category: "HydrogenLauncher"
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/Hydrogen/launcher.ini"
        property list<string> recent: []
        property list<string> pins: []
        property bool custom: false
    }

    function pin(app) {
        const ids = pinned.map(a => a.id)
        history.pins = ids.includes(app.id) ? ids.filter(id => id !== app.id) : [app.id, ...ids].slice(0, 7)
        history.custom = true
    }

    function launch(app) {
        history.recent = [app.id, ...history.recent.filter(id => id !== app.id)].slice(0, 20)
        Services.Apps.launch(app)
        dismiss()
    }

    readonly property var actions: [
        {name: "Lock Screen", detail: "Lock the current session", glyph: "lock", command: ["loginctl", "lock-session"]},
        {name: "Reload Hyprland", detail: "Reapply compositor configuration", glyph: "refresh", command: ["hyprctl", "reload"]},
        {name: "Toggle Do Not Disturb", detail: muted ? "Resume notification popups" : "Silence notification popups", glyph: "notifications_off", run: () => muted = !muted},
        {name: "Power Profile: " + Services.PowerProfile.profile, detail: Services.PowerProfile.available ? "Cycle power modes" : "Requires powerprofilesctl", glyph: "speed", run: () => Services.PowerProfile.cycleProfile()},
        {name: "Screenshot Region", detail: "Copy a selection to the clipboard", glyph: "screenshot_region", command: ["sh", "-c", 'area=$(slurp) && grim -g "$area" - | wl-copy']},
        {name: "Suspend System", detail: "Enter low-power sleep", glyph: "bedtime", command: ["systemctl", "suspend"]}
    ]

    property var paths: []
    property string fileError: ""
    onTabChanged: if (tab === 4) Services.Clipboard.refresh()
    readonly property string fileQuery: tab === 2 ? query : ""
    onFileQueryChanged: {
        paths = []
        fileError = ""
        findFiles.running = false
        debounce.restart()
    }
    Timer {
        id: debounce
        interval: 180
        onTriggered: if (root.fileQuery) {
            findFiles.term = root.fileQuery
            findFiles.running = true
        }
    }
    Process {
        id: findFiles
        property string term
        command: ["fd", "-0", "-i", "-F", "-t", "f", "--max-results", "80", "--", term, Quickshell.env("HOME")]
        onExited: code => {
            if (code !== 0 && term === root.fileQuery) root.fileError = "File search requires fd"
        }
        stdout: StdioCollector {
            onStreamFinished: if (findFiles.term === root.fileQuery)
                root.paths = text.split("\0").filter(Boolean)
        }
    }

    readonly property var results: {
        const q = query.toLowerCase()
        if (tab === 2)
            return paths.map(path => ({name: path.split("/").pop(), detail: path, glyph: "description", command: ["xdg-open", path]}))
        if (tab === 3)
            return actions.filter(a => a.name.toLowerCase().includes(q))
        if (tab === 4)
            return Services.Clipboard.history.filter(c => c.preview.toLowerCase().includes(q))
                .map(c => ({name: c.preview, detail: "Copy to clipboard", glyph: "content_paste", run: () => Services.Clipboard.copyItem(c.id)}))

        let entries = apps
        if (home) {
            const recent = history.recent.map(id => apps.find(a => a.id === id)).filter(Boolean)
            entries = recent.length ? recent : apps.slice(0, 4)
        } else if (q) {
            const score = a => {
                const name = a.name.toLowerCase()
                return name === q ? 0 : name.startsWith(q) ? 1 : name.includes(q) ? 2 : 3
            }
            entries = Services.Apps.searchApps(q).sort((a,b) => score(a) - score(b) || a.name.localeCompare(b.name))
        }
        const rows = entries.map(a => ({name: a.name, detail: a.genericName || a.comment || a.id, app: a}))
        if (tab === 0 && q)
            rows.push({name: "Search the web for “" + query + "”", detail: "DuckDuckGo", glyph: "travel_explore",
                       command: ["xdg-open", "https://duckduckgo.com/?q=" + encodeURIComponent(query)]})
        return rows
    }

    function activate(index) {
        const item = results[index]
        if (!item) return
        if (item.app) return launch(item.app)
        dismiss()
        if (item.run) item.run()
        else Quickshell.execDetached(item.command)
    }
}

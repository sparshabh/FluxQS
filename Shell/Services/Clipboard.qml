pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.Settings.User as UserSettings

Singleton {
    id: clipboard

    property bool available: false
    property bool loading: false
    property string error: ""
    property var history: []             // [{ id: "123", preview: "copied text", raw: "123\tcopied text" }]
    property int maxItems: UserSettings.Clipboard.maxItems

    function refresh() {
        if (!available) {
            loading = false
            return
        }
        if (listProcess.running)
            return
        loading = true
        error = ""
        listProcess.running = true
    }

    function copyItem(itemId) {
        if (!available || !itemId) return
        Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", String(itemId)])
    }

    function deleteItem(itemId) {
        if (!available || !itemId || deleteProcess.running) return
        deleteProcess.command = ["sh", "-c", "printf \"%s\\t\\n\" \"$1\" | cliphist delete", "sh", String(itemId)]
        deleteProcess.running = true
    }

    function clearHistory() {
        if (!available || clearProcess.running) return
        clearProcess.running = true
    }

    Process {
        id: checkProcess
        command: ["sh", "-c", "command -v cliphist >/dev/null 2>&1 && command -v wl-copy >/dev/null 2>&1"]
        onExited: (code, status) => {
            clipboard.available = (code === 0)
            if (clipboard.available) {
                clipboard.errorColor = ""
                clipboard.refresh()
            } else {
                clipboard.loading = false
                clipboard.errorColor = "cliphist or wl-copy not installed"
            }
        }
    }

    Process {
        id: listProcess
        command: ["cliphist", "list"]

        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n").filter(line => line.trim().length > 0)
                const parsed = []
                const limit = Math.min(lines.length, clipboard.maxItems)

                for (let i = 0; i < limit; i++) {
                    const line = lines[i]
                    const tabIdx = line.indexOf("\t")
                    if (tabIdx !== -1) {
                        const id = line.slice(0, tabIdx)
                        const preview = line.slice(tabIdx + 1)
                        parsed.push({ id: id, preview: preview, raw: line })
                    }
                }

                clipboard.history = parsed
                clipboard.loading = false
            }
        }

        onExited: (code, status) => {
            if (code !== 0) {
                clipboard.loading = false
                clipboard.errorColor = "cliphist list failed with exit code " + code
            }
        }
    }

    Process {
        id: deleteProcess
        onExited: clipboard.refresh()
    }

    Process {
        id: clearProcess
        command: ["cliphist", "wipe"]
        onExited: {
            clipboard.history = []
            clipboard.refresh()
        }
    }

    Component.onCompleted: checkProcess.running = true
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property int maxVisible: 4
    property int defaultTimeoutMs: 4000
    readonly property ListModel items: ListModel {}
    property var _rawNotifs: ({})

    signal notificationReceived(var entry)

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true

        onNotification: notif => {
            notif.tracked = true
            const id = String(notif.id ?? Date.now())
            root._rawNotifs[id] = notif

            const actions = []
            if (notif.actions) {
                for (let i = 0; i < notif.actions.length; i++) {
                    const a = notif.actions[i]
                    const key = String(a.identifier ?? a.id ?? i)
                    const text = String(a.text ?? a.label ?? key)
                    actions.push({ key: key, text: text })
                }
            }

            const entry = {
                id: id,
                appName: notif.appName || "",
                appIcon: notif.appIcon || notif.desktopEntry || "",
                summary: notif.summary || "Notification",
                body: notif.body || "",
                urgent: notif.urgency === NotificationUrgency.Critical,
                actionsJson: JSON.stringify(actions)
            }

            root.items.insert(0, entry)
            while (root.items.count > root.maxVisible) {
                const removed = root.items.get(root.items.count - 1)
                if (removed && removed.id) delete root._rawNotifs[removed.id]
                root.items.remove(root.items.count - 1)
            }

            dismissTimer.restart()
            root.notificationReceived(entry)
        }
    }

    Timer {
        id: dismissTimer
        interval: root.defaultTimeoutMs
        repeat: false
        onTriggered: {
            root.dismissOldest()
            if (root.items.count > 0) dismissTimer.restart()
        }
    }

    function actionsFor(notifId) {
        const notif = root._rawNotifs[String(notifId)]
        if (!notif || !notif.actions) return []
        const out = []
        for (let i = 0; i < notif.actions.length; i++) {
            const a = notif.actions[i]
            out.push({
                key: String(a.identifier ?? a.id ?? i),
                text: String(a.text ?? a.label ?? a.identifier ?? "Action")
            })
        }
        return out
    }

    function invokeAction(notifId, actionKey) {
        const notif = root._rawNotifs[String(notifId)]
        if (!notif || !notif.actions) return false
        for (let i = 0; i < notif.actions.length; i++) {
            const a = notif.actions[i]
            const key = String(a.identifier ?? a.id ?? i)
            if (key === String(actionKey)) {
                if (typeof a.invoke === "function") a.invoke()
                else if (typeof notif.invokeAction === "function") notif.invokeAction(key)
                return true
            }
        }
        return false
    }

    function dismissById(notifId) {
        const target = String(notifId)
        for (let i = 0; i < items.count; i++) {
            const row = items.get(i)
            if (row && String(row.id) === target) {
                delete root._rawNotifs[target]
                items.remove(i)
                return
            }
        }
    }

    function dismissAt(index) {
        if (index >= 0 && index < items.count) {
            const entry = items.get(index)
            if (entry && entry.id) delete root._rawNotifs[entry.id]
            items.remove(index)
        }
    }

    function dismissOldest() {
        if (items.count > 0) {
            const entry = items.get(items.count - 1)
            if (entry && entry.id) delete root._rawNotifs[entry.id]
            items.remove(items.count - 1)
        }
    }

    function clearAll() {
        items.clear()
        root._rawNotifs = ({})
        dismissTimer.stop()
    }
}

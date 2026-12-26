import QtQuick
import qs.Services

Column {
    id: stack
    width: 380
    spacing: 8

    Repeater {
        model: Notifications.items

        delegate: NotificationToast {
            width: 380
            height: 68
            itemIndex: index
            notifId: model.id !== undefined ? model.id : index
            appName: model.appName !== undefined ? model.appName : ""
            summary: model.summary !== undefined ? model.summary : ""
            body: model.body !== undefined ? model.body : ""
            urgent: model.urgent !== undefined ? model.urgent : false
            onDismissRequested: (idx, nid) => {
                if (idx >= 0 && idx < Notifications.items.count) {
                    Notifications.dismissAt(idx)
                }
            }
        }
    }
}

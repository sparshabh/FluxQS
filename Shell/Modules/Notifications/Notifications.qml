import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Services

Scope {
    id: notificationsScope
    property bool ceremonySuppressed: false

    readonly property var notifModel: (typeof Notifications !== "undefined" && Notifications.items) ? Notifications.items : null
    readonly property int notifCount: notifModel ? notifModel.count : 0

    PanelWindow {
        id: notifWin
        visible: !notificationsScope.ceremonySuppressed && notificationsScope.notifCount > 0

        anchors {
            top: true
            right: true
        }
        margins {
            top: 48
            bottom: 0
            right: 20
        }

        implicitWidth: 640
        implicitHeight: Math.min(900, notifColumn.implicitHeight + 16)
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-notifications"

        Column {
            id: notifColumn
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 12

            Repeater {
                model: notificationsScope.notifModel

                delegate: NotificationToast {
                    required property var modelData
                    notifData: modelData
                    onDismissed: {
                        if (typeof Notifications !== "undefined" && Notifications.dismissById) {
                            Notifications.dismissById(modelData && modelData.id)
                        } else if (modelData && modelData.dismiss) {
                            modelData.dismiss()
                        }
                    }
                }
            }
        }
    }
}

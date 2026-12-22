import QtQuick
import Quickshell
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData ?? null

    signal toggleDashboard()
    signal toggleOverview()

    anchors {
        bottom: true
        left: true
        right: true
    }

    color: "transparent"

    implicitHeight: barPills.implicitHeight + Positions.barMargin
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Positions.exclusiveZone

    Pills {
        id: barPills
        anchors.fill: parent
        onToggleDashboard: bar.toggleDashboard()
        onToggleOverview: bar.toggleOverview()
    }
}

import QtQuick
import Quickshell
import qs.Modules.Bar
import qs.Modules.Bar.Widgets

PanelWindow {
    id: bar

    required property var modelData
    screen: modelData ?? null

    signal toggleLauncher()
    signal toggleDashboard()
    signal toggleOverview()

    anchors {
        top: true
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
        onToggleLauncher: bar.toggleLauncher()
        onToggleDashboard: bar.toggleDashboard()
        onToggleOverview: bar.toggleOverview()
    }
}

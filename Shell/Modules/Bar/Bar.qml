import QtQuick
import Quickshell
import qs.Modules.Bar.Widgets

PanelWindow {
    id: bar

    property var modelData: null
    screen: modelData ?? null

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
        onToggleDashboard: bar.toggleDashboard()
        onToggleOverview: bar.toggleOverview()
    }
}

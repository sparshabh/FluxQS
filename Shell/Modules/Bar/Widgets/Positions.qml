pragma Singleton
import QtQuick
import qs.Modules.Bar

QtObject {
    // Top bar & section alignment
    readonly property int barMargin: Variables.barImplicitMargin
    readonly property int exclusiveZone: Variables.exclusiveZone
    readonly property int sectionSpacing: Variables.barSectionSpacing
    readonly property int groupSpacing: Variables.groupPillSpacing

    // Left section: [Hydrogen, Search, Overview] pill + Window pill
    readonly property int leftGroupSpacing: Variables.leftGroupSpacing
    readonly property int hydrogenHitAreaExtra: Variables.hydrogenHitAreaExtra
    readonly property int overviewHitAreaExtra: Variables.overviewHitAreaExtra
    readonly property int searchContentSpacing: Variables.searchContentSpacing
    readonly property int windowContentSpacing: Variables.windowContentSpacing
    readonly property int windowTextSpacing: Variables.windowTextSpacing

    // Center section: [Clock, Weather, Media] pill + Workspaces pill
    readonly property int clockWeatherSpacing: Variables.centerClockWeatherSpacing
    readonly property int mediaSpacing: Variables.centerMediaSpacing
    readonly property int clockSpacing: Variables.clockGroupSpacing
    readonly property int weatherSpacing: Variables.weatherGroupSpacing
    readonly property int workspaceSpacing: Variables.workspaceSpacing

    // Media inner positions
    readonly property int mediaInnerPadding: Variables.mediaInnerPadding
    readonly property int mediaArtLeftMargin: Variables.mediaArtLeftMargin
    readonly property int mediaControlsRightMargin: Variables.mediaControlsRightMargin
    readonly property int mediaControlsSpacing: Variables.mediaControlsSpacing

    // Right section: Tray pill, Tools pill, Battery/Controls pill
    readonly property int rightGroupSpacing: Variables.groupPillSpacing
}

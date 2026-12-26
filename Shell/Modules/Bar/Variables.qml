pragma Singleton
import QtQuick

QtObject {
    // Corner radii
    readonly property real pillRadius: 15
    readonly property real searchRadius: pillRadius
    readonly property real iconButtonRadius: 10

    // Bar & layout spacing
    readonly property int barImplicitMargin: 12
    readonly property int exclusiveZone: 40
    readonly property int barSectionSpacing: 12
    readonly property int groupPillSpacing: 8
    readonly property int pillPadding: 4

    // Left group: [Hydrogen, Search, Overview] pill + Window pill
    readonly property int leftGroupSpacing: 5
    readonly property int leftPillWidthExtra: 10
    readonly property int leftPillHeightExtra: 8
    readonly property int hydrogenIconSize: 22
    readonly property int hydrogenHitAreaExtra: 12
    readonly property int overviewIconSize: 20
    readonly property int overviewHitAreaExtra: 12

    // Window widget
    readonly property int windowPillWidthExtra: 22
    readonly property int windowContentSpacing: 8
    readonly property int windowTextSpacing: 1
    readonly property int windowIconSize: 20
    readonly property int windowTitleFontSize: 12
    readonly property int windowWorkspaceFontSize: 10
    readonly property int windowMaxWidth: 200

    // Search widget
    readonly property int searchHeight: 28
    readonly property int searchMinWidth: 100
    readonly property int searchWidthPadding: 32
    readonly property int searchContentSpacing: 7
    readonly property int searchIconSize: 14

    // Center group: [Clock, Weather, Media] pill + Workspaces pill
    readonly property int centerPillWidthExtra: 25
    readonly property int centerClockWeatherSpacing: 15
    readonly property int centerMediaSpacing: 14
    readonly property int clockGroupSpacing: 5
    readonly property int weatherGroupSpacing: 5

    // Workspaces widget
    readonly property int workspaceCount: 10
    readonly property int workspaceSlotSize: 22
    readonly property int workspaceSpacing: 4
    readonly property int workspaceFontSize: 12
    readonly property int workspaceActiveDotSize: 5
    readonly property int workspaceSlideDuration: 180

    // Media widget
    readonly property int mediaHeight: 28
    readonly property int mediaActiveWidth: 126
    readonly property int mediaInnerPadding: 3
    readonly property int mediaArtSize: 20
    readonly property int mediaArtRadius: 10
    readonly property int mediaArtLeftMargin: 6
    readonly property int mediaArtIconSize: 13
    readonly property int mediaControlsRightMargin: 8
    readonly property int mediaControlsSpacing: 4
    readonly property int mediaSideButtonSize: 20
    readonly property int mediaSideButtonRadius: 10
    readonly property int mediaPlayButtonSize: 22
    readonly property int mediaPlayButtonRadius: 11
    readonly property int mediaControlIconSize: 13
    readonly property int mediaPlayIconSize: 15
    readonly property int mediaSampleCount: 24
    readonly property int mediaBorderWidth: 1
    readonly property real mediaBorderOpacity: 0.5

}

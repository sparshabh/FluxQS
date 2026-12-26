pragma Singleton

import QtQuick
import Quickshell

// User-configurable look and feel.
Singleton {
    id: appearance

    // ------------------------------------------------------------------
    // Typography
    // ------------------------------------------------------------------
    property string fontFamily: "Google Sans Flex"
    property string monoFontFamily: "Google Sans Flex"

    property int fontWeight: 670
    property int fontWeightMedium: 550
    property int fontWeightDemiBold: 600
    property int fontWeightBold: 700

    property int fontSize: 13
    property int fontSizeSmall: 11
    property int fontSizeLarge: 16
    property int fontSizeHuge: 20

    readonly property font font: Qt.font({
        family: appearance.fontFamily,
        weight: appearance.fontWeight,
        pixelSize: appearance.fontSize
    })
    readonly property font monoFont: Qt.font({
        family: appearance.monoFontFamily,
        weight: appearance.fontWeight,
        pixelSize: appearance.fontSize
    })

    // ------------------------------------------------------------------
    // Shape
    // ------------------------------------------------------------------
    property int radius: 5
    property int radiusLarge: 12
    property int radiusFull: 999
    property int borderWidth: 1
    readonly property int spacing: 6
    readonly property int padding: 10

    // ------------------------------------------------------------------
    // Motion
    // ------------------------------------------------------------------
    property int animFast: 150
    property int animNormal: 250
    property int animSlow: 400
    property int easingCurve: Easing.OutCubic

    // ------------------------------------------------------------------
    // Surfaces
    // ------------------------------------------------------------------
    property bool blurEnabled: false
    property real backgroundOpacity: 1.0
    property real panelOpacity: 1.0
    property bool shadowsEnabled: false
}

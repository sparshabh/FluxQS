pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var palette: ({})

    FileView {
        id: colorFile
        path: Quickshell.env("HOME") + "/.config/Hydrogen/Colors/Colors/quickshell/quickshell.json"
        watchChanges: true
        blockLoading: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.palette = JSON.parse(text())
            } catch (e) {
                console.warn("Colors.qml JSON parse error:", e)
            }
        }
    }

    readonly property color blue: root.palette.blue ?? "#82B1FF"
    readonly property color error: root.palette.error ?? "#ffb4ab"
    readonly property color error_container: root.palette.error_container ?? "#93000a"
    readonly property color green: root.palette.green ?? "#00E676"
    readonly property color inverse_on_surface: root.palette.inverse_on_surface ?? "#392e2b"
    readonly property color inverse_primary: root.palette.inverse_primary ?? "#8f4c36"
    readonly property color inverse_surface: root.palette.inverse_surface ?? "#f1dfda"
    readonly property color on_error: root.palette.on_error ?? "#690005"
    readonly property color on_error_container: root.palette.on_error_container ?? "#ffdad6"
    readonly property color on_primary: root.palette.on_primary ?? "#561f0d"
    readonly property color on_primary_container: root.palette.on_primary_container ?? "#ffdbd0"
    readonly property color on_secondary: root.palette.on_secondary ?? "#442a22"
    readonly property color on_secondary_container: root.palette.on_secondary_container ?? "#ffdbd0"
    readonly property color on_surface: root.palette.on_surface ?? "#f1dfda"
    readonly property color on_surface_variant: root.palette.on_surface_variant ?? "#d8c2bc"
    readonly property color on_tertiary: root.palette.on_tertiary ?? "#3a3005"
    readonly property color on_tertiary_container: root.palette.on_tertiary_container ?? "#f4e2a7"
    readonly property color orange: root.palette.orange ?? "#FFAB40"
    readonly property color outline: root.palette.outline ?? "#a08c87"
    readonly property color outline_variant: root.palette.outline_variant ?? "#53433f"
    readonly property color pink: root.palette.pink ?? "#FF4081"
    readonly property color primary: root.palette.primary ?? "#ffb59e"
    readonly property color primary_container: root.palette.primary_container ?? "#723521"
    readonly property color purple: root.palette.purple ?? "#AA00FF"
    readonly property color red: root.palette.red ?? "#FF8A80"
    readonly property color sapphire: root.palette.sapphire ?? "#536DFE"
    readonly property color secondary: root.palette.secondary ?? "#e7bdb1"
    readonly property color secondary_container: root.palette.secondary_container ?? "#5d4037"
    readonly property color surface: root.palette.surface ?? "#1a110f"
    readonly property color surface_bright: root.palette.surface_bright ?? "#423734"
    readonly property color surface_container: root.palette.surface_container ?? "#271d1b"
    readonly property color surface_container_high: root.palette.surface_container_high ?? "#322825"
    readonly property color surface_container_highest: root.palette.surface_container_highest ?? "#3d322f"
    readonly property color surface_container_low: root.palette.surface_container_low ?? "#231917"
    readonly property color surface_container_lowest: root.palette.surface_container_lowest ?? "#140c0a"
    readonly property color surface_dim: root.palette.surface_dim ?? "#1a110f"
    readonly property color surface_variant: root.palette.surface_variant ?? "#53433f"
    readonly property color tertiary: root.palette.tertiary ?? "#d7c68d"
    readonly property color tertiary_container: root.palette.tertiary_container ?? "#52461a"
    readonly property color yellow: root.palette.yellow ?? "#FFFF8D"
    readonly property color text: root.on_surface
}

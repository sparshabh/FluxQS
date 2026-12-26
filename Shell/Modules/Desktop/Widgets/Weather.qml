import QtQuick
import Quickshell
import Quickshell.Io
import qs.Components
import qs.Modules.Desktop

Item {
    id: root
    implicitWidth: 316
    implicitHeight: 168
    width: implicitWidth
    height: implicitHeight

    property string city: "Bharatpur"
    property string timezone: "Asia/Kathmandu"
    property string unit: "C"
    property string temperatureText: "16°"
    property string conditionText: "Partly Cloudy"
    property int weatherCode: 2
    property bool isNight: {
        const h = new Date().getHours()
        return h < 6 || h >= 18
    }

    readonly property string profilePath: Quickshell.env("HOME") + "/.config/Hydrogen/Settings/UserProfile.json"

    function colorOr(primaryColor, fallbackColor) {
        return primaryColor !== undefined ? primaryColor : fallbackColor
    }

    function repaintGlyphs() {
        scallopBadge.requestPaint()
        glyphCanvas.requestPaint()
    }

    onIsNightChanged: repaintGlyphs()
    onWeatherCodeChanged: repaintGlyphs()

    FileView {
        id: profileReader
        path: root.profilePath
        watchChanges: true
        onLoaded: root.applyProfile(text())
        onLoadFailed: root.triggerWeatherFetch()
    }

    function triggerWeatherFetch() {
        if (!weatherProc.running) {
            weatherProc.running = true
        }
    }

    function applyProfile(rawText) {
        if (!rawText || !rawText.trim()) return
        try {
            const data = JSON.parse(rawText)
            if (data.location && data.location.city) root.city = String(data.location.city)
            if (data.location && data.location.timezone) root.timezone = String(data.location.timezone)
            if (data.preferences && data.preferences.temperatureUnit) {
                root.unit = String(data.preferences.temperatureUnit).toUpperCase() === "F" ? "F" : "C"
            }
        } catch (e) {
            console.warn("Weather.qml: failed to parse UserProfile.json:", e)
        }
        root.triggerWeatherFetch()
    }

    function mapWmo(code) {
        if (code === 0) return "Clear Sky"
        if (code === 1) return "Mainly Clear"
        if (code === 2) return "Partly Cloudy"
        if (code === 3) return "Overcast"
        if (code === 45 || code === 48) return "Foggy"
        if (code >= 51 && code <= 57) return "Drizzle"
        if (code >= 61 && code <= 67) return "Rain"
        if (code >= 71 && code <= 77) return "Snow"
        if (code >= 80 && code <= 82) return "Showers"
        if (code >= 95) return "Thunderstorm"
        return "Partly Cloudy"
    }

    Process {
        id: weatherProc
        command: [
            "python3",
            Quickshell.env("HOME") + "/.config/quickshell/Scripts/weather.py",
            root.city,
            root.timezone,
            root.unit
        ]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = JSON.parse(line)
                    if (typeof d.temp === "number") root.temperatureText = d.temp + "°"
                    if (typeof d.code === "number") {
                        root.weatherCode = d.code
                        root.conditionText = root.mapWmo(d.code)
                    }
                    if (typeof d.is_day === "number") root.isNight = (d.is_day === 0)
                    root.repaintGlyphs()
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 900000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.triggerWeatherFetch()
    }

    Connections {
        target: Colors
        ignoreUnknownSignals: true
        function onPaletteChanged() { root.repaintGlyphs() }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 32
        color: Colors.surface_container_lowest

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            // Top location row
            Row {
                width: parent.width
                spacing: 6

                Text {
                    id: cityIcon
                    text: "󰍎"
                    color: Colors.on_surface_variant
                    font.family: Variables.fontFamily
                    font.pixelSize: 15
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    id: cityLabel
                    text: root.city
                    color: Colors.on_surface
                    font.family: Variables.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            // Main badge + temp + condition row
            Row {
                width: parent.width
                spacing: 20

                Item {
                    id: badgeWrap
                    width: 78
                    height: 78
                    anchors.verticalCenter: parent.verticalCenter

                    Canvas {
                        id: scallopBadge
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const cx = width / 2
                            const cy = height / 2
                            const lobes = 14
                            const outerR = width * 0.48
                            const innerR = width * 0.41

                            ctx.beginPath()
                            const steps = lobes * 2
                            for (let i = 0; i <= steps; i++) {
                                const angle = (i / steps) * Math.PI * 2
                                const r = (i % 2 === 0) ? outerR : innerR
                                const x = cx + Math.cos(angle) * r
                                const y = cy + Math.sin(angle) * r
                                if (i === 0) ctx.moveTo(x, y)
                                else ctx.lineTo(x, y)
                            }
                            ctx.closePath()
                            ctx.fillStyle = root.colorOr(Colors.surface_container_high, Colors.surface_container)
                            ctx.fill()
                        }
                    }

                    Canvas {
                        id: glyphCanvas
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            const w = width
                            const h = height

                            const mx = w * 0.56
                            const my = h * 0.43
                            const mr = w * 0.23

                            ctx.save()
                            if (!root.isNight && root.weatherCode <= 2) {
                                ctx.beginPath()
                                ctx.arc(mx, my, mr * 0.88, 0, Math.PI * 2)
                                ctx.fillStyle = Colors.primary
                                ctx.fill()
                            } else {
                                ctx.beginPath()
                                ctx.arc(mx, my, mr, 0, Math.PI * 2)
                                ctx.fillStyle = root.colorOr(Colors.primary_fixed_dim, Colors.primary)
                                ctx.fill()

                                ctx.globalCompositeOperation = "destination-out"
                                ctx.beginPath()
                                ctx.arc(mx + mr * 0.58, my - mr * 0.28, mr * 0.86, 0, Math.PI * 2)
                                ctx.fillStyle = "#000000"
                                ctx.fill()
                            }
                            ctx.restore()

                            const cx = w * 0.37
                            const cy = h * 0.67
                            const s = w / 78

                            function drawCloudPath(offsetX, offsetY, scaleBoost) {
                                ctx.beginPath()
                                ctx.arc(cx - 10 * s + offsetX, cy + 3 * s + offsetY, (7.5 + scaleBoost) * s, Math.PI * 0.5, Math.PI * 1.5)
                                ctx.arc(cx + 0.5 * s + offsetX, cy - 3 * s + offsetY, (10.5 + scaleBoost) * s, Math.PI * 1.05, Math.PI * 1.95)
                                ctx.arc(cx + 11.5 * s + offsetX, cy + 2.5 * s + offsetY, (7.5 + scaleBoost) * s, Math.PI * 1.5, Math.PI * 0.5)
                                ctx.lineTo(cx - 10 * s + offsetX, cy + 10.5 * s + offsetY)
                                ctx.closePath()
                            }

                            ctx.save()
                            ctx.globalCompositeOperation = "destination-out"
                            drawCloudPath(0, -1 * s, 3.2)
                            ctx.fillStyle = "#000000"
                            ctx.fill()
                            ctx.restore()

                            ctx.save()
                            drawCloudPath(0, 0, 0)
                            ctx.fillStyle = root.colorOr(Colors.primary_fixed, root.colorOr(Colors.on_surface, "#e6e8f4"))
                            ctx.fill()
                            ctx.restore()
                        }
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Text {
                        text: root.temperatureText
                        color: Colors.on_surface
                        font.family: Variables.fontFamily
                        font.pixelSize: 38
                        font.weight: Font.Medium
                        font.letterSpacing: -1.1
                    }

                    Text {
                        text: root.conditionText
                        color: Colors.on_surface_variant
                        font.family: Variables.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Normal
                        font.letterSpacing: -0.2
                    }
                }
            }
        }
    }
}

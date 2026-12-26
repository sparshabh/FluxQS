import QtQuick
import qs.Components
import qs.Settings.User as UserSettings
import qs.Components.Controls

StyledRect {
    id: root

    property int padding: UserSettings.Appearance.padding
    default property alias contentChildren: content.data

    color: Colors.surface_container_lowest
    radius: UserSettings.Appearance.radiusLarge
    border.width: 1
    border.color: Colors.outline_variant
    implicitWidth: content.implicitWidth + padding * 2
    implicitHeight: content.implicitHeight + padding * 2

    Item {
        id: content
        anchors.fill: parent
        anchors.margins: root.padding
    
        // Pure-QML concave corner cutouts matching the card radius (no QtQuick.Effects)
        Canvas {
            id: cornerCutouts
            anchors.fill: parent
            z: 50
            property real cutoutRadius: (typeof card !== "undefined" && card.radius !== undefined) ? card.radius : 26
            property color cutoutColor: "#000000"
            onCutoutRadiusChanged: requestPaint()
            onCutoutColorChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            function drawCorner(ctx, cx, cy, r, startAngle, endAngle) {
                ctx.beginPath()
                ctx.moveTo(cx, cy)
                ctx.arc(cx, cy, r, startAngle, endAngle, false)
                ctx.closePath()
                ctx.fill()
            }

            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                const r = Math.max(0, Math.min(cutoutRadius, width / 2, height / 2))
                if (r <= 0) return
                ctx.fillStyle = cutoutColor
                // Top-left, top-right, bottom-right, bottom-left inverted wedges
                drawCorner(ctx, 0, 0, r, 0, Math.PI / 2)
                drawCorner(ctx, width, 0, r, Math.PI / 2, Math.PI)
                drawCorner(ctx, width, height, r, Math.PI, Math.PI * 1.5)
                drawCorner(ctx, 0, height, r, Math.PI * 1.5, Math.PI * 2)
            }
        }
}
}

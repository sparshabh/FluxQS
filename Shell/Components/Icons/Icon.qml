import QtQuick
import Qt5Compat.GraphicalEffects
import qs.Components
import qs.Services

// Material Symbols glyph, or an SVG override from Assets/icons/Custom/.
Item {
    id: root

    property string name: ""
    property real size: Icons.size
    property color color: Colors.text
    property color colorEnd: "transparent"
    property int weight: Icons.weight
    property bool tint: false

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    readonly property url svg: Icons.svgSource(root.name)
    readonly property bool hasSvg: String(root.svg).length > 0
    readonly property bool gradient: root.colorEnd.a > 0
    readonly property bool svgTinted: root.hasSvg && (root.tint || root.gradient)

    Image {
        id: svgImage
        anchors.fill: parent
        source: root.svg
        sourceSize: Qt.size(Math.max(1, Math.round(root.size * 2)),
                            Math.max(1, Math.round(root.size * 2)))
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: root.hasSvg && !root.svgTinted
    }

    Text {
        id: glyphMask
        anchors.fill: parent
        text: root.name
        color: "white"
        font: Icons.font(root.size, root.weight)
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.NoWrap
        visible: false
    }

    LinearGradient {
        id: gradientPaint
        anchors.fill: parent
        start: Qt.point(0, 0)
        end: Qt.point(root.width, root.height)
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.color }
            GradientStop { position: 1.0; color: root.colorEnd }
        }
        visible: false
    }

    ColorOverlay {
        anchors.fill: svgImage
        source: svgImage
        color: root.color
        visible: root.hasSvg && root.tint && !root.gradient
                 && svgImage.status === Image.Ready
    }

    Text {
        anchors.fill: parent
        visible: !root.hasSvg && !root.gradient
        text: root.name
        color: root.color
        font: Icons.font(root.size, root.weight)
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        wrapMode: Text.NoWrap
    }

    OpacityMask {
        anchors.fill: parent
        visible: root.gradient
        source: gradientPaint
        maskSource: root.hasSvg ? svgImage : glyphMask
    }
}

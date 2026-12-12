import QtQuick
import QtQuick.Shapes
import qs

Shape {
    property alias path: svg.path

    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: Theme.glass
        strokeColor: Theme.line
        strokeWidth: 1
        PathSvg { id: svg }
    }
}

import QtQuick
import QtQuick.Effects

// soft shadow around a rectangle, cut out underneath so it doesn't darken the glass on top
Item {
    id: root

    property real radius
    // room for the blur
    readonly property int pad: 20

    Item {
        id: shade
        anchors { fill: parent; margins: -root.pad }
        visible: false
        layer.enabled: true

        RectangularShadow {
            anchors { fill: parent; margins: root.pad }
            radius: root.radius
            blur: 14
            offset.y: 3
            color: Qt.rgba(0, 0, 0, 0.5)
        }
    }

    Item {
        id: hole
        anchors.fill: shade
        visible: false
        layer.enabled: true

        Rectangle {
            anchors { fill: parent; margins: root.pad }
            radius: root.radius
        }
    }

    MultiEffect {
        anchors.fill: shade
        source: shade
        maskEnabled: true
        maskInverted: true
        maskSource: hole
    }
}

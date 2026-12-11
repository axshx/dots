import QtQuick
import QtQuick.Effects
import Quickshell
import qs

// the svgs here have a white stroke, recolored at runtime
Item {
    id: root

    property string name
    property color color: Theme.text
    property int size: 16

    implicitWidth: size
    implicitHeight: size

    Image {
        id: image
        anchors.fill: parent
        source: root.name ? "file://" + Quickshell.shellPath("icons/" + root.name + ".svg") : ""
        sourceSize: Qt.size(root.size, root.size)
        visible: false
    }

    MultiEffect {
        anchors.fill: image
        source: image
        colorization: 1
        colorizationColor: root.color
    }
}

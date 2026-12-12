import QtQuick
import QtQuick.Controls.impl
import Quickshell
import qs

// the svgs here have a white stroke, recolored at runtime
Item {
    id: root

    property string name
    property alias color: image.color
    property int size: 16

    implicitWidth: size
    implicitHeight: size

    IconImage {
        id: image
        anchors.fill: parent
        source: root.name ? "file://" + Quickshell.shellPath("icons/" + root.name + ".svg") : ""
        sourceSize: Qt.size(root.size, root.size)
        color: Theme.text
    }
}

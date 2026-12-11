import QtQuick
import qs

Item {
    id: root

    property real s: 1
    property alias icon: glyph.name
    signal clicked(var mouse)
    signal scrolled(real delta)

    implicitWidth: 30 * s
    implicitHeight: 24 * s

    Rectangle {
        anchors.fill: parent
        radius: 6 * root.s
        color: Theme.surfaceHigh
        opacity: mouse.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Icon {
        id: glyph
        anchors.centerIn: parent
        size: Math.round(16 * root.s)
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => root.clicked(m)
        onWheel: w => root.scrolled(w.angleDelta.y / 120)
    }
}

import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    property real s: 1
    property real value: 0
    property alias icon: glyph.name
    signal moved(real value)

    Layout.fillWidth: true
    implicitHeight: 24 * s

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.surfaceHigh

        // never narrower than its height so the icon always sits on the fill
        Rectangle {
            width: Math.max(height, parent.width * Math.min(root.value, 1))
            height: parent.height
            radius: height / 2
            color: Theme.accent
        }
    }

    Icon {
        id: glyph
        x: 5 * root.s
        anchors.verticalCenter: parent.verticalCenter
        size: Math.round(14 * root.s)
        color: Theme.bg
    }

    MouseArea {
        anchors.fill: parent
        onPressed: m => root.moved(Math.max(0, Math.min(1, m.x / width)))
        onPositionChanged: m => root.moved(Math.max(0, Math.min(1, m.x / width)))
    }
}

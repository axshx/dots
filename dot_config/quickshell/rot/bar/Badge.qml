import QtQuick
import qs

// round icon, accent-filled when on
Rectangle {
    id: root

    property real s: 1
    property alias icon: glyph.name
    property bool active: false
    property real diameter: 28

    implicitWidth: diameter * s
    implicitHeight: diameter * s
    radius: width / 2
    color: active ? Theme.accent : Theme.withAlpha(Theme.text, 0.12)

    Icon {
        id: glyph
        anchors.centerIn: parent
        size: Math.round(root.diameter * 0.54 * root.s)
        color: root.active ? Theme.bg : Theme.text
    }
}

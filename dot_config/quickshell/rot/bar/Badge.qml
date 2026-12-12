import QtQuick
import qs

// icon on a soft tile, brighter when on
Rectangle {
    id: root

    property real s: 1
    property alias icon: glyph.name
    property bool active: false
    property real diameter: 28

    implicitWidth: diameter * s
    implicitHeight: diameter * s
    radius: width / 4
    color: Theme.withAlpha(Theme.text, active ? 0.22 : 0.06)

    Icon {
        id: glyph
        anchors.centerIn: parent
        size: Math.round(root.diameter * 0.54 * root.s)
        color: root.active ? Theme.text : Theme.subtext
    }
}

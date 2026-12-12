import QtQuick
import qs

Rectangle {
    id: root

    property real s: 1
    property bool checked: false
    signal toggled()

    implicitWidth: 34 * s
    implicitHeight: 20 * s
    radius: height / 2
    color: Theme.withAlpha(Theme.text, checked ? 0.4 : 0.12)

    Rectangle {
        width: parent.height - 4 * root.s
        height: width
        radius: width / 2
        y: 2 * root.s
        x: root.checked ? parent.width - width - y : y
        color: root.checked ? Theme.text : Theme.subtext
        Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.toggled()
    }
}

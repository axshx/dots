import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    property real s: 1
    property real value: 0
    property alias lowIcon: low.name
    property alias highIcon: high.name
    signal moved(real value)

    Layout.fillWidth: true
    implicitHeight: 22 * s

    Icon {
        id: low
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        size: Math.round(14 * root.s)
        color: Theme.subtext
    }

    Icon {
        id: high
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        size: Math.round(16 * root.s)
        color: Theme.subtext
    }

    Item {
        id: track
        readonly property real knob: 16 * root.s

        anchors { left: low.right; right: high.left; top: parent.top; bottom: parent.bottom; leftMargin: 8 * root.s; rightMargin: 8 * root.s }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 5 * root.s
            radius: height / 2
            color: Theme.withAlpha(Theme.text, 0.15)

            Rectangle {
                width: knob.x + knob.width / 2
                height: parent.height
                radius: height / 2
                color: Theme.accent
            }
        }

        Rectangle {
            id: knob
            anchors.verticalCenter: parent.verticalCenter
            x: (parent.width - width) * Math.min(Math.max(root.value, 0), 1)
            width: track.knob
            height: width
            radius: width / 2
            color: Theme.text
        }

        MouseArea {
            anchors.fill: parent
            function pick(x) { root.moved(Math.min(Math.max((x - track.knob / 2) / (width - track.knob), 0), 1)); }
            onPressed: m => pick(m.x)
            onPositionChanged: m => pick(m.x)
        }
    }
}

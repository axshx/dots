import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    property real s: 1
    property alias text: label.text
    property string icon: ""
    property string detail: ""
    property bool checked: false
    signal clicked()

    Layout.fillWidth: true
    implicitHeight: 30 * s

    Rectangle {
        anchors.fill: parent
        radius: 6 * root.s
        color: Theme.surfaceHigh
        opacity: mouse.containsMouse ? 1 : 0
    }

    RowLayout {
        anchors { fill: parent; leftMargin: 8 * root.s; rightMargin: 8 * root.s }
        spacing: 8 * root.s

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: Math.round(15 * root.s)
        }

        Label {
            id: label
            s: root.s
            Layout.fillWidth: true
        }

        Label {
            visible: root.detail !== ""
            s: root.s
            subtle: true
            text: root.detail
        }

        Icon {
            visible: root.checked
            name: "check"
            size: Math.round(14 * root.s)
            color: Theme.accent
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}

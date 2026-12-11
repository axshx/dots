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
        anchors { fill: parent; leftMargin: -6 * root.s; rightMargin: -6 * root.s }
        radius: Theme.radius - 2
        color: Theme.withAlpha(Theme.text, 0.07)
        opacity: mouse.containsMouse ? 1 : 0
    }

    RowLayout {
        anchors.fill: parent
        spacing: 10 * root.s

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

        Caption {
            visible: root.detail !== ""
            s: root.s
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

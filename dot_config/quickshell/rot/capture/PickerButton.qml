import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    property real s: 1
    property string icon
    property string text
    property bool record: false
    signal clicked()

    implicitWidth: Math.max(80 * s, label.implicitWidth + 20 * s)
    implicitHeight: 64 * s

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.withAlpha(Theme.text, 0.09)
        opacity: mouse.containsMouse ? 1 : 0
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 6 * root.s

        Icon {
            Layout.alignment: Qt.AlignHCenter
            name: root.icon
            size: Math.round(22 * root.s)
            color: root.record ? Theme.error : Theme.text
        }

        Caption {
            id: label
            Layout.alignment: Qt.AlignHCenter
            s: root.s
            text: root.text
            color: Theme.text
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}

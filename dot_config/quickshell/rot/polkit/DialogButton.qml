import QtQuick
import QtQuick.Layouts
import qs

Rectangle {
    id: root

    property real s: 1
    property alias text: label.text
    property bool primary: false
    signal clicked()

    Layout.fillWidth: true
    implicitHeight: 32 * s
    radius: Theme.radius
    color: primary ? Theme.accent : Theme.withAlpha(Theme.text, mouse.containsMouse ? 0.16 : 0.1)
    opacity: primary && mouse.containsMouse ? 0.9 : 1

    Label {
        id: label
        anchors.centerIn: parent
        s: root.s
        color: root.primary ? Theme.bg : Theme.text
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}

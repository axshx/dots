import QtQuick
import QtQuick.Layouts
import qs

Item {
    id: root

    property real s: 1
    property alias icon: badge.icon
    property alias active: badge.active
    property alias title: title.text
    property alias caption: caption.text
    property bool clickable: true
    signal clicked()

    Layout.fillWidth: true
    implicitHeight: Math.max(36 * s, row.implicitHeight)

    Rectangle {
        anchors { fill: parent; margins: -6 * root.s }
        radius: Theme.radius
        color: Theme.withAlpha(Theme.text, 0.07)
        opacity: mouse.containsMouse && root.clickable ? 1 : 0
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 10 * root.s

        Badge { id: badge; s: root.s }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1 * root.s

            Title {
                id: title
                s: root.s
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                maximumLineCount: 2
            }

            Caption {
                id: caption
                s: root.s
                visible: text !== ""
                Layout.fillWidth: true
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.clickable
        onClicked: root.clicked()
    }
}

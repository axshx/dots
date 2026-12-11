import QtQuick
import QtQuick.Layouts
import qs

Rectangle {
    id: root

    property real s: 1
    default property alias content: column.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 24 * s
    radius: Theme.radius + 4
    color: Theme.withAlpha(Theme.text, 0.07)

    ColumnLayout {
        id: column
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 12 * root.s }
        spacing: 8 * root.s
    }
}

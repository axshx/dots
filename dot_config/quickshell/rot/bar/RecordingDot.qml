import QtQuick
import QtQuick.Layouts
import qs

// shown while recording; clicking stops it
Item {
    id: root

    property real s: 1
    property real now: Date.now()
    readonly property int seconds: Math.max(0, Math.floor((now - Capture.startedAt) / 1000))

    visible: Capture.recording
    implicitWidth: row.implicitWidth + 16 * s
    implicitHeight: 24 * s

    Timer {
        running: Capture.recording
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = Date.now()
    }

    Rectangle {
        anchors.fill: parent
        radius: 6 * root.s
        color: Theme.surfaceHigh
        opacity: mouse.containsMouse ? 1 : 0
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6 * root.s

        Rectangle {
            implicitWidth: 8 * root.s
            implicitHeight: 8 * root.s
            radius: width / 2
            color: Theme.error
        }

        Caption {
            s: root.s
            color: Theme.text
            text: Math.floor(root.seconds / 60) + ":" + String(root.seconds % 60).padStart(2, "0")
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: Capture.stop()
    }
}

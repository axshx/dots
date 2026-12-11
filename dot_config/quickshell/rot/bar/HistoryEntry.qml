import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs

// one saved notification, laid out like a banner
RowLayout {
    id: root

    required property var entry
    property real s: 1

    function when(time) {
        const d = new Date(time);
        return d.toDateString() === new Date().toDateString() ? Qt.formatTime(d, "HH:mm") : Qt.formatDateTime(d, "ddd d MMM");
    }

    spacing: 12 * s

    Item {
        Layout.alignment: Qt.AlignTop
        implicitWidth: 32 * root.s
        implicitHeight: 32 * root.s

        IconImage {
            visible: root.entry.icon !== ""
            anchors.fill: parent
            source: root.entry.icon
        }

        Badge {
            visible: root.entry.icon === ""
            anchors.centerIn: parent
            s: root.s
            diameter: 32
            icon: "bell"
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2 * root.s

        RowLayout {
            Layout.fillWidth: true
            Caption { s: root.s; text: root.entry.app; Layout.fillWidth: true }
            Caption { s: root.s; text: root.when(root.entry.time) }
        }

        Title { s: root.s; text: root.entry.summary; Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2 }

        Label {
            s: root.s
            text: root.entry.body
            visible: text !== ""
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            maximumLineCount: 3
            color: Theme.withAlpha(Theme.text, 0.85)
        }
    }
}

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs

Item {
    id: root

    property real s: 1

    Image {
        id: wallpaper
        anchors.fill: parent
        source: Config.wallpaper ? "file://" + Config.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    MultiEffect {
        anchors.fill: wallpaper
        source: wallpaper
        blurEnabled: true
        blur: 1
        blurMax: 64
        autoPaddingEnabled: false
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.3)
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.18
        spacing: 0

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Math.round(22 * root.s)
            font.weight: Font.Medium
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Math.round(112 * root.s)
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.62
        spacing: 10 * root.s

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 260 * root.s
            implicitHeight: 38 * root.s
            radius: height / 2
            color: Theme.withAlpha(Theme.text, 0.16)
            border.width: 1
            border.color: Theme.withAlpha(Theme.text, input.activeFocus ? 0.3 : 0.12)

            TextInput {
                id: input

                anchors { fill: parent; leftMargin: 18 * root.s; rightMargin: 18 * root.s }
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Math.round(14 * root.s)
                focus: true
                clip: true
                readOnly: Lock.busy
                onAccepted: Lock.submit(text)
                Component.onCompleted: forceActiveFocus()

                Connections {
                    target: Lock
                    function onFailuresChanged() { input.text = ""; }
                }

                Label {
                    visible: !input.text
                    anchors.centerIn: parent
                    s: root.s
                    color: Theme.withAlpha(Theme.text, 0.6)
                    text: Lock.busy ? "Checking…" : "Enter Password"
                }
            }
        }

        Caption {
            Layout.alignment: Qt.AlignHCenter
            s: root.s
            color: Theme.text
            text: Lock.message
            opacity: text ? 1 : 0
        }
    }
}

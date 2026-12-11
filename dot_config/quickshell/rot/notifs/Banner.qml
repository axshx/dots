import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs
import qs.bar

Item {
    id: root

    required property Notification modelData
    property real s: 1
    readonly property string image: Notifs.iconUrl(modelData.image)
    readonly property string icon: Notifs.appIcon(modelData)
    readonly property var buttons: modelData.actions.filter(a => a.identifier !== "default")

    implicitWidth: 360 * s
    implicitHeight: card.height

    Timer {
        running: root.modelData.urgency !== NotificationUrgency.Critical && !hover.hovered
        interval: 5000
        onTriggered: Notifs.hide(root.modelData)
    }

    RectangularShadow {
        anchors.fill: card
        radius: card.radius
        blur: 14
        offset.y: 3
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    Rectangle {
        id: card

        width: parent.width
        height: column.implicitHeight + 24 * root.s
        radius: Theme.radius + 8
        color: Theme.withAlpha(Theme.bg, 0.85)

        HoverHandler { id: hover }

        TapHandler {
            onTapped: {
                const open = root.modelData.actions.find(a => a.identifier === "default");
                if (open)
                    open.invoke();
                else
                    root.modelData.dismiss();
            }
        }

        ColumnLayout {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 * root.s }
            spacing: 10 * root.s

            RowLayout {
                Layout.fillWidth: true
                spacing: 12 * root.s

                Item {
                    Layout.alignment: Qt.AlignTop
                    implicitWidth: 36 * root.s
                    implicitHeight: 36 * root.s

                    Image {
                        visible: root.image !== ""
                        anchors.fill: parent
                        source: root.image
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectCrop
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: mask
                        }
                    }

                    Rectangle {
                        id: mask
                        anchors.fill: parent
                        radius: Theme.radius
                        visible: false
                        layer.enabled: true
                    }

                    IconImage {
                        visible: root.image === "" && root.icon !== ""
                        anchors.fill: parent
                        source: root.icon
                    }

                    Badge {
                        visible: root.image === "" && root.icon === ""
                        anchors.centerIn: parent
                        s: root.s
                        diameter: 36
                        icon: "bell"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2 * root.s

                    Caption { s: root.s; text: root.modelData.appName; Layout.fillWidth: true; Layout.rightMargin: 20 * root.s }
                    Title { s: root.s; text: Notifs.plain(root.modelData.summary); Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2 }
                    Label {
                        s: root.s
                        text: Notifs.plain(root.modelData.body)
                        visible: text !== ""
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        color: Theme.withAlpha(Theme.text, 0.85)
                    }
                }
            }

            RowLayout {
                visible: root.buttons.length > 0
                Layout.fillWidth: true
                spacing: 8 * root.s

                Repeater {
                    model: root.buttons

                    Rectangle {
                        required property NotificationAction modelData

                        Layout.fillWidth: true
                        implicitHeight: 30 * root.s
                        radius: Theme.radius
                        color: Theme.withAlpha(Theme.text, actionHover.hovered ? 0.16 : 0.09)

                        HoverHandler { id: actionHover }
                        TapHandler { onTapped: parent.modelData.invoke() }

                        Label {
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width - 16 * root.s)
                            s: root.s
                            text: parent.modelData.text
                        }
                    }
                }
            }
        }

        Rectangle {
            visible: hover.hovered
            anchors { top: parent.top; right: parent.right; margins: 8 * root.s }
            width: 22 * root.s
            height: width
            radius: width / 2
            color: Theme.withAlpha(Theme.text, closeHover.hovered ? 0.2 : 0.1)

            HoverHandler { id: closeHover }
            TapHandler { onTapped: root.modelData.dismiss() }

            Icon {
                anchors.centerIn: parent
                name: "x"
                size: Math.round(13 * root.s)
            }
        }
    }
}

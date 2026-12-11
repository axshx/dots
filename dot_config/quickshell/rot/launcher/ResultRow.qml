import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs
import qs.bar

Item {
    id: root

    // { kind: "app" | "calc" | "mode" | "clip" | "header", title, caption, icon, image }
    required property var modelData
    required property int index
    property real s: 1
    property bool selected: false
    signal activated()
    signal hovered(point position)

    width: ListView.view.width
    implicitHeight: modelData.kind === "header" ? 28 * s : 44 * s

    Caption {
        visible: root.modelData.kind === "header"
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 10 * root.s; bottomMargin: 4 * root.s }
        s: root.s
        font.weight: Font.DemiBold
        text: root.modelData.title
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.withAlpha(Theme.accent, 0.28)
        visible: root.selected
    }

    RowLayout {
        visible: root.modelData.kind !== "header"
        anchors { fill: parent; leftMargin: 10 * root.s; rightMargin: 10 * root.s }
        spacing: 12 * root.s

        Item {
            implicitWidth: 28 * root.s
            implicitHeight: 28 * root.s

            IconImage {
                visible: root.modelData.kind === "app"
                anchors.fill: parent
                source: root.modelData.kind === "app" ? Quickshell.iconPath(root.modelData.icon, "application-x-executable") : ""
            }

            Image {
                visible: root.modelData.image !== undefined
                anchors.fill: parent
                source: root.modelData.image ? "file://" + root.modelData.image : ""
                sourceSize: Qt.size(56 * root.s, 56 * root.s)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Badge {
                visible: root.modelData.kind !== "app" && root.modelData.image === undefined
                anchors.centerIn: parent
                s: root.s
                icon: root.modelData.kind === "app" ? "" : root.modelData.icon ?? ""
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1 * root.s

            Title { s: root.s; text: root.modelData.title; Layout.fillWidth: true; maximumLineCount: 1 }
            Caption { s: root.s; text: root.modelData.caption ?? ""; visible: text !== ""; Layout.fillWidth: true }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.modelData.kind !== "header"
        hoverEnabled: true
        onPositionChanged: m => root.hovered(mapToItem(null, m.x, m.y))
        onClicked: root.activated()
    }
}

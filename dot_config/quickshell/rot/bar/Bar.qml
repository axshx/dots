import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property real s: Config.scaleFor(modelData.name)
    readonly property int barHeight: Math.round(34 * s)
    // room around the pill so the shadow isn't clipped
    readonly property int shadowPad: 12

    screen: modelData
    WlrLayershell.namespace: "rot-bar"
    anchors { top: true; left: true; right: true }
    margins { left: Theme.edge - shadowPad; right: Theme.edge - shadowPad }
    implicitHeight: Theme.top + barHeight + shadowPad
    exclusiveZone: Theme.top + barHeight
    color: "transparent"
    mask: Region { item: panel }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 14
        offset.y: 3
        color: Qt.rgba(0, 0, 0, 0.6)
    }

    Rectangle {
        id: panel

        anchors { top: parent.top; left: parent.left; right: parent.right; topMargin: Theme.top; leftMargin: root.shadowPad; rightMargin: root.shadowPad }
        height: root.barHeight
        radius: Theme.radius
        color: Theme.withAlpha(Theme.bg, 0.72)

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 6 * root.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6 * root.s

            BarButton { s: root.s; icon: "flame" }
            Workspaces { s: root.s; output: root.modelData.name }
        }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2 * root.s

            Tray { s: root.s }
            BluetoothButton { s: root.s }
            NetworkButton { s: root.s }
            VolumeButton { s: root.s }
            BarButton { s: root.s; icon: "sliders-horizontal" }
            Clock { s: root.s; Layout.leftMargin: 8 * root.s }
        }
    }
}

import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs

RowLayout {
    id: root

    required property string output
    property real s: 1

    spacing: 4 * s

    Repeater {
        // special workspaces have negative ids
        model: Hyprland.workspaces.values
            .filter(ws => ws.id > 0 && ws.monitor?.name === root.output && (ws.active || ws.toplevels.values.length > 0))
            .sort((x, y) => x.id - y.id)

        Rectangle {
            id: pill

            required property HyprlandWorkspace modelData

            implicitWidth: (modelData.active ? 30 : 20) * root.s
            implicitHeight: 18 * root.s
            radius: height / 2
            color: modelData.active ? Theme.accent : Theme.surfaceHigh

            Text {
                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.modelData.active ? Theme.bg : Theme.subtext
                font.family: Theme.font
                font.pixelSize: Math.round(11 * root.s)
                font.weight: Font.Medium
            }

            MouseArea {
                anchors.fill: parent
                onClicked: pill.modelData.activate()
            }
        }
    }
}

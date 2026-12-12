import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs

RowLayout {
    id: root

    required property string output
    property real s: 1

    spacing: 4 * s

    Repeater {
        // keeps buttons alive across workspace changes so their colors can fade; special workspaces have negative ids
        model: ScriptModel {
            values: Hyprland.workspaces.values
                .filter(ws => ws.id > 0 && ws.monitor?.name === root.output && (ws.active || ws.toplevels.values.length > 0))
                .sort((x, y) => x.id - y.id)
        }

        Rectangle {
            id: button

            required property HyprlandWorkspace modelData

            implicitWidth: 24 * root.s
            implicitHeight: 22 * root.s
            radius: 6 * root.s
            color: Theme.withAlpha(Theme.text, modelData.active ? 0.14 : 0)

            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }

            Text {
                anchors.centerIn: parent
                text: button.modelData.name
                color: button.modelData.active ? Theme.text : Theme.subtext
                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }
                font.family: Theme.font
                font.pixelSize: Math.round(12 * root.s)
                font.weight: Font.Medium
            }

            MouseArea {
                anchors.fill: parent
                onClicked: button.modelData.activate()
            }
        }
    }
}

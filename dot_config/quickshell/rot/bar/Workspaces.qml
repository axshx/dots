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
        // keeps pills alive across workspace changes so they can stretch; special workspaces have negative ids
        model: ScriptModel {
            values: Hyprland.workspaces.values
                .filter(ws => ws.id > 0 && ws.monitor?.name === root.output && (ws.active || ws.toplevels.values.length > 0))
                .sort((x, y) => x.id - y.id)
        }

        Rectangle {
            id: pill

            required property HyprlandWorkspace modelData

            implicitWidth: (modelData.active ? 30 : 20) * root.s
            implicitHeight: 18 * root.s
            radius: height / 2
            color: modelData.active ? Theme.accent : Theme.surfaceHigh

            Behavior on implicitWidth { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
            Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }

            Text {
                anchors.centerIn: parent
                text: pill.modelData.name
                color: pill.modelData.active ? Theme.bg : Theme.subtext
                Behavior on color { ColorAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }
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

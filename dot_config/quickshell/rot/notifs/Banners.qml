import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property real s: Config.scaleFor(modelData.name)
    // transparent room around the stack for the banner shadows
    readonly property int pad: 16

    screen: modelData
    visible: Notifs.banners.length > 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "rot-notifs"
    // sits below the bar's exclusive zone
    anchors { top: true; right: true }
    // reaches the screen edge so banners can slide in from off screen
    margins.top: 10 * s - pad
    implicitWidth: column.width + pad + Theme.edge
    implicitHeight: column.height + pad * 2
    color: "transparent"
    mask: Region { item: column }

    Column {
        id: column
        x: root.pad
        y: root.pad
        spacing: 10 * root.s

        // the rest of the stack glides when a banner arrives or leaves
        move: Transition {
            NumberAnimation { property: "y"; duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
        }

        Repeater {
            // a plain array would rebuild every banner, and replay its slide, whenever one arrives
            model: ScriptModel { values: Notifs.banners }

            Banner { s: root.s }
        }
    }
}

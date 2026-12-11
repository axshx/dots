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
    margins { top: 10 * s - pad; right: Theme.edge - pad }
    implicitWidth: column.width + pad * 2
    implicitHeight: column.height + pad * 2
    color: "transparent"
    mask: Region { item: column }

    Column {
        id: column
        x: root.pad
        y: root.pad
        spacing: 10 * root.s

        Repeater {
            model: Notifs.banners

            Banner { s: root.s }
        }
    }
}

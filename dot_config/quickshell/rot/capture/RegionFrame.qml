import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

// outlines a region recording from just outside it, so the frame isn't recorded
PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var region: Capture.recording ? Capture.region : null
    readonly property int line: 2

    screen: modelData
    visible: region !== null
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "rot-capture-frame"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region {}

    Rectangle {
        visible: root.region !== null
        x: (root.region?.x ?? 0) - root.modelData.x - root.line
        y: (root.region?.y ?? 0) - root.modelData.y - root.line
        width: (root.region?.width ?? 0) + root.line * 2
        height: (root.region?.height ?? 0) + root.line * 2
        color: "transparent"
        border.width: root.line
        border.color: Theme.accent
    }
}

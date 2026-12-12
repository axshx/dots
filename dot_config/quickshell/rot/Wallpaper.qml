import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    id: root

    required property ShellScreen modelData
    property Image front: a

    screen: modelData
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "rot-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: Theme.bg

    // the incoming image loads in the hidden slot, then fades over the old one
    function show(path) {
        const back = front === a ? b : a;
        // clearing first makes re-showing the same path still reach Ready
        back.source = "";
        back.source = path ? "file://" + path : "";
    }

    Component.onCompleted: show(Config.wallpaper)

    Connections {
        target: Config
        function onWallpaperChanged() { root.show(Config.wallpaper); }
    }

    component Slot: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width, root.height)
        asynchronous: true
        opacity: root.front === this ? 1 : 0
        onStatusChanged: if (status === Image.Ready) root.front = this
        // drop the faded-out image so it doesn't sit decoded in memory
        onOpacityChanged: if (opacity === 0 && status === Image.Ready) source = ""
        Behavior on opacity { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }
    }

    Slot { id: a }
    Slot { id: b }
}

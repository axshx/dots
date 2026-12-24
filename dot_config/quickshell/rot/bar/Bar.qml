import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

PanelWindow {
    id: root

    required property ShellScreen modelData
    required property var launcher
    readonly property real s: Config.scaleFor(modelData.name)
    readonly property bool launching: launcher.open && launcher.openOn === modelData
    readonly property int barHeight: Math.round(30 * s)
    // the open drop, and the last one shown, which keeps its size while the panel closes
    property Item drop: null
    property Item shown: null
    // 0 closed, 1 open
    property real openness: 0
    readonly property bool closed: drop === null && openness === 0

    onLaunchingChanged: {
        if (launching) {
            launcher.ui.parent = launcherDrop.column;
            drop = launcherDrop;
        } else if (drop === launcherDrop) {
            drop = null;
        }
    }

    onDropChanged: {
        if (drop !== launcherDrop && launching)
            launcher.open = false;
        if (drop) {
            shown = drop;
            shrink.stop();
            grow.restart();
        } else {
            grow.stop();
            shrink.restart();
        }
    }

    NumberAnimation { id: grow; target: root; property: "openness"; to: 1; duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    NumberAnimation { id: shrink; target: root; property: "openness"; to: 0; duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.exit }

    screen: modelData
    WlrLayershell.namespace: "rot-bar"
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.top + barHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { item: panel }

    // reserves the bar's space
    PanelWindow {
        screen: root.modelData
        WlrLayershell.namespace: "rot-zone"
        anchors { top: true; left: true; right: true }
        implicitHeight: 1
        exclusiveZone: Theme.top + root.barHeight
        color: "transparent"
        mask: Region {}
    }

    // a grab clears at once when nothing was clicked, so the launcher, opened by a key, catches outside clicks itself
    HyprlandFocusGrab {
        windows: [root, sheet]
        active: root.drop !== null && root.drop !== launcherDrop
        onCleared: root.drop = null
    }

    // drops get their own fullscreen window, mapped only while one is out, since it holds over 100 MiB of vram;
    // hyprland stretches the old frame when a window resizes, so the bar's window keeps its size
    PanelWindow {
        id: sheet

        screen: root.modelData
        visible: !root.closed
        WlrLayershell.namespace: "rot-drop"
        WlrLayershell.keyboardFocus: root.drop === launcherDrop ? WlrKeyboardFocus.Exclusive : root.drop ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {
            item: catcher
            Region { item: dropArea }
        }

        MouseArea {
            id: catcher
            y: panel.y + panel.height
            width: root.drop === launcherDrop ? parent.width : 0
            height: parent.height - y
            onClicked: root.drop = null
        }

        // cuts the shadow off at the bar, so the panel looks like part of it
        Item {
            y: dropArea.y
            width: parent.width
            height: parent.height - y
            clip: true

            Shadow {
                x: dropArea.x
                width: dropArea.width
                height: dropArea.height
                radius: dropArea.radius
                opacity: root.openness
            }
        }

        Rectangle {
            id: dropArea

            property real contentHeight: root.shown?.implicitHeight ?? 0
            readonly property real center: root.shown?.target ? root.shown.target.mapToItem(panel, root.shown.target.width / 2, 0).x + panel.x : panel.x + panel.width / 2

            // whole pixels keep the edges crisp
            x: Math.round(Math.max(0, Math.min(root.width - width, center - width / 2)))
            y: panel.y + panel.height
            width: Math.round(root.shown?.implicitWidth ?? 0)
            // unrolls at full opacity, since hyprland drops the blur below half
            height: Math.round(contentHeight * root.openness)
            radius: Theme.radius
            color: Theme.glass
            clip: true

            // moving between drops slides and resizes the open panel; opening from closed starts in place
            Behavior on x { enabled: root.openness > 0; NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
            Behavior on width { enabled: root.openness > 0; NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
            Behavior on contentHeight { enabled: root.openness > 0; NumberAnimation { duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }

            Drop {
                id: launcherDrop
                bar: root
                s: root.s
                contentWidth: 592
            }
        }
    }

    Rectangle {
        id: panel

        // drops inside the bar's buttons look these up, since the window isn't part of the item tree
        readonly property var bar: root
        readonly property Item dropArea: dropArea

        x: Theme.edge
        y: Theme.top
        width: parent.width - Theme.edge * 2
        height: root.barHeight
        radius: Theme.radius
        color: Theme.glass

        RowLayout {
            anchors.left: parent.left
            anchors.leftMargin: 6 * root.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6 * root.s

            SessionButton { s: root.s }
            Workspaces { s: root.s; output: root.modelData.name }
        }

        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 4 * root.s
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2 * root.s

            RecordingDot { s: root.s }
            Tray { s: root.s }
            BluetoothButton { s: root.s }
            NetworkButton { s: root.s }
            VolumeButton { s: root.s }
            ControlCenterButton { s: root.s }
            Clock { s: root.s }
        }
    }
}

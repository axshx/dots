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
    readonly property int barHeight: Math.round(34 * s)
    readonly property real fillet: 8 * s
    readonly property real corner: Theme.radius + 2
    // the open drop, and the last one shown, which keeps its size while the panel closes
    property Item drop: null
    property Item shown: null
    // 0 closed, 1 open
    property real openness: 0
    // the sheet has drawn a frame, so its glass covers the bar's
    property bool covered: false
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

    // the bar's outline, from the drop's left edge clockwise to its right edge; half pixels keep the 1px strokes crisp
    function barPath(l, rt) {
        const x0 = panel.x + 0.5, y0 = panel.y + 0.5, x1 = x0 + panel.width - 1, y1 = y0 + panel.height - 1, r = Theme.radius;
        return `M ${l} ${y1} L ${x0 + r} ${y1} A ${r} ${r} 0 0 1 ${x0} ${y1 - r} L ${x0} ${y0 + r} A ${r} ${r} 0 0 1 ${x0 + r} ${y0}`
            + ` L ${x1 - r} ${y0} A ${r} ${r} 0 0 1 ${x1} ${y0 + r} L ${x1} ${y1 - r} A ${r} ${r} 0 0 1 ${x1 - r} ${y1} L ${rt} ${y1}`;
    }

    // the bar and the drop hanging out of it as one shape, so they blur as one
    function sheetPath() {
        if (dropArea.height <= 0.5)
            return barPath(panel.x + panel.width / 2, panel.x + panel.width / 2) + " Z";
        const l = Math.round(dropArea.x) + 0.5, rt = l + Math.round(dropArea.width) - 1, f = Math.min(fillet, dropArea.height / 2);
        const h = dropArea.height, y1 = panel.y + panel.height - 0.5, b = y1 + Math.round(h), c = Math.min(corner, h / 2);
        return barPath(l - f, rt + f) + ` A ${f} ${f} 0 0 0 ${rt} ${y1 + f} L ${rt} ${b - c} A ${c} ${c} 0 0 1 ${rt - c} ${b}`
            + ` L ${l + c} ${b} A ${c} ${c} 0 0 1 ${l} ${b - c} L ${l} ${y1 + f} A ${f} ${f} 0 0 0 ${l - f} ${y1} Z`;
    }

    Glass { id: glass; visible: !root.covered || root.closed; path: root.barPath(panel.x + panel.width / 2, panel.x + panel.width / 2) + " Z" }

    Connections {
        target: glass.Window.window
        function onFrameSwapped() { if (root.closed) root.covered = false; }
    }

    // drops get their own fullscreen window, mapped only while one is out, since it holds over 100 MiB of vram;
    // hyprland stretches the old frame when a window resizes, so the bar's window keeps its size
    PanelWindow {
        id: sheet

        screen: root.modelData
        // stays up until the bar has drawn its own glass again
        visible: !root.closed || root.covered
        WlrLayershell.namespace: "rot-drop"
        WlrLayershell.keyboardFocus: root.drop === launcherDrop ? WlrKeyboardFocus.Exclusive : root.drop ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {
            item: catcher
            Region { item: dropArea }
        }

        Connections {
            target: catcher.Window.window
            function onFrameSwapped() { if (!root.closed) root.covered = true; }
        }

        MouseArea {
            id: catcher
            y: panel.y + panel.height
            width: root.drop === launcherDrop ? parent.width : 0
            height: parent.height - y
            onClicked: root.drop = null
        }

        Glass { path: root.sheetPath() }

        Item {
            id: dropArea

            property real contentHeight: root.shown?.implicitHeight ?? 0
            readonly property real center: root.shown?.target ? root.shown.target.mapToItem(panel, root.shown.target.width / 2, 0).x + panel.x : panel.x + panel.width / 2
            readonly property real minX: panel.x + Theme.radius + root.fillet
            readonly property real maxX: panel.x + panel.width - Theme.radius - root.fillet - width

            x: Math.max(minX, Math.min(maxX, center - width / 2))
            y: panel.y + panel.height
            width: root.shown?.implicitWidth ?? 0
            height: contentHeight * root.openness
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

    Item {
        id: panel

        // drops inside the bar's buttons look these up, since the window isn't part of the item tree
        readonly property var bar: root
        readonly property Item dropArea: dropArea

        x: Theme.edge
        y: Theme.top
        width: parent.width - Theme.edge * 2
        height: root.barHeight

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

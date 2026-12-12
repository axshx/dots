import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs

// covers the whole screen so drops can grow out of the bar; the mask keeps everything else click-through
PanelWindow {
    id: root

    required property ShellScreen modelData
    required property var launcher
    readonly property real s: Config.scaleFor(modelData.name)
    readonly property bool launching: launcher.open && launcher.openOn === modelData
    readonly property int barHeight: Math.round(34 * s)
    readonly property real fillet: 12 * s
    readonly property real corner: Theme.radius + 8
    // the open drop, and the last one shown, which keeps its size while the panel closes
    property Item drop: null
    property Item shown: null
    // 0 closed, 1 open; overshoots past 1 while settling
    property real openness: 0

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

    NumberAnimation { id: grow; target: root; property: "openness"; to: 1; duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial }
    NumberAnimation { id: shrink; target: root; property: "openness"; to: 0; duration: 250; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.exit }

    screen: modelData
    WlrLayershell.namespace: "rot-bar"
    WlrLayershell.keyboardFocus: drop === launcherDrop ? WlrKeyboardFocus.Exclusive : drop ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
        item: catcher
        Region { item: panel }
        Region { item: dropArea }
    }

    // reserves the bar's space, which the fullscreen window can't do itself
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
        windows: [root]
        active: root.drop !== null && root.drop !== launcherDrop
        onCleared: root.drop = null
    }

    MouseArea {
        id: catcher
        width: root.drop === launcherDrop ? parent.width : 0
        height: parent.height
        onClicked: root.drop = null
    }

    function outline() {
        const x0 = panel.x, y0 = panel.y, x1 = x0 + panel.width, y1 = y0 + panel.height, r = Theme.radius;
        let d = `M ${x0} ${y0 + r} A ${r} ${r} 0 0 1 ${x0 + r} ${y0} L ${x1 - r} ${y0} A ${r} ${r} 0 0 1 ${x1} ${y0 + r} L ${x1} ${y1 - r} A ${r} ${r} 0 0 1 ${x1 - r} ${y1}`;
        const h = dropArea.height;
        if (h > 0.5) {
            const f = Math.min(fillet, h / 2), c = Math.min(corner, h / 2);
            const l = dropArea.x, rt = l + dropArea.width, b = y1 + h;
            d += ` L ${rt + f} ${y1} A ${f} ${f} 0 0 0 ${rt} ${y1 + f} L ${rt} ${b - c} A ${c} ${c} 0 0 1 ${rt - c} ${b}`;
            d += ` L ${l + c} ${b} A ${c} ${c} 0 0 1 ${l} ${b - c} L ${l} ${y1 + f} A ${f} ${f} 0 0 0 ${l - f} ${y1}`;
        }
        return d + ` L ${x0 + r} ${y1} A ${r} ${r} 0 0 1 ${x0} ${y1 - r} Z`;
    }

    RectangularShadow {
        anchors.fill: panel
        radius: Theme.radius
        blur: 14
        offset.y: 3
        color: Qt.rgba(0, 0, 0, 0.6)
    }

    // starts below the bar's edge so its blur doesn't darken the bar through the glass
    RectangularShadow {
        visible: dropArea.height > 1
        x: dropArea.x
        y: dropArea.y + 16
        width: dropArea.width
        height: Math.max(0, dropArea.height - 16)
        radius: root.corner
        blur: 14
        offset.y: 3
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: Theme.glass
            strokeColor: "transparent"
            PathSvg { path: root.outline() }
        }
    }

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
        Behavior on x { enabled: root.openness > 0; NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on width { enabled: root.openness > 0; NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
        Behavior on contentHeight { enabled: root.openness > 0; NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }

        Drop {
            id: launcherDrop
            bar: root
            s: root.s
            contentWidth: 592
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

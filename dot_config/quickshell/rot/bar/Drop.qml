import QtQuick
import QtQuick.Layouts
import qs

// a panel that hangs from the bar under its target; the bar draws its background and carries it between drops
Item {
    id: root

    // the bar item it hangs under; without one it hangs under the middle of the bar
    property Item target: null
    property real s: 1
    property real contentWidth: 300
    default property alias content: column.data
    property var bar: null
    readonly property alias column: column
    readonly property bool open: bar !== null && bar.drop === root
    // also true while the panel is still closing around this drop
    readonly property bool showing: bar !== null && bar.shown === root && bar.openness > 0

    function toggle() {
        bar.drop = open ? null : root;
    }

    function close() {
        if (open)
            bar.drop = null;
    }

    // drops are declared inside bar buttons but drawn in the bar's drop area
    Component.onCompleted: {
        if (bar)
            return;
        let p = target;
        while (p && p.dropArea === undefined)
            p = p.parent;
        bar = p.bar;
        parent = p.dropArea;
    }

    anchors.horizontalCenter: parent?.horizontalCenter
    // slides down with the panel's bottom edge while opening, then stays put while the panel resizes around it
    y: bar ? (bar.openness - 1) * parent.contentHeight : 0
    implicitWidth: (contentWidth + 28) * s
    implicitHeight: column.implicitHeight + 28 * s
    width: implicitWidth
    height: implicitHeight
    visible: opacity > 0
    opacity: bar?.shown === root ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 14 * root.s }
        spacing: 12 * root.s
    }
}

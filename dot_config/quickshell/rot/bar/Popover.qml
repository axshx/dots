import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs

PopupWindow {
    id: root

    required property Item target
    property real s: 1
    property real contentWidth: 300
    default property alias content: column.data
    property real closedAt: 0
    // transparent room around the panel for its shadow
    readonly property int pad: 16

    // clicking the bar button closes the popup through the focus grab first, so the click would reopen it
    function toggle() {
        if (!visible && Date.now() - closedAt < 300)
            return;
        visible = !visible;
    }

    onVisibleChanged: if (!visible) closedAt = Date.now()

    anchor.item: target
    anchor.rect.y: target.height + 10 * s - pad
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    implicitWidth: panel.width + pad * 2
    implicitHeight: panel.height + pad * 2
    color: "transparent"
    grabFocus: true

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 14
        offset.y: 3
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    Rectangle {
        id: panel

        x: root.pad
        y: root.pad
        width: (root.contentWidth + 28) * root.s
        height: column.implicitHeight + 28 * root.s
        radius: Theme.radius + 8
        color: Theme.withAlpha(Theme.bg, 0.85)

        ColumnLayout {
            id: column
            anchors { fill: parent; margins: 14 * root.s }
            spacing: 12 * root.s
        }
    }
}

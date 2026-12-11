import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs

PanelWindow {
    id: window

    readonly property real s: Config.scaleFor(screen?.name ?? "")

    visible: Capture.pickerOpen
    screen: Quickshell.screens.find(sc => sc.name === Capture.output) ?? Quickshell.screens[0]
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "rot-capture"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    onVisibleChanged: if (visible) keys.forceActiveFocus()

    MouseArea {
        anchors.fill: parent
        onClicked: Capture.pickerOpen = false
    }

    Item {
        id: keys
        Keys.onEscapePressed: Capture.pickerOpen = false
        Keys.onReturnPressed: Capture.screenshot(true)
    }

    RectangularShadow {
        anchors.fill: panel
        radius: panel.radius
        blur: 18
        offset.y: 4
        color: Qt.rgba(0, 0, 0, 0.5)
    }

    Rectangle {
        id: panel

        x: (parent.width - width) / 2
        y: parent.height - height - 90 * window.s
        width: row.implicitWidth + 20 * window.s
        height: row.implicitHeight + 20 * window.s
        radius: Theme.radius + 8
        color: Theme.withAlpha(Theme.bg, 0.85)

        // keeps clicks on the panel from closing it
        MouseArea { anchors.fill: parent }

        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 4 * window.s

            PickerButton { s: window.s; icon: "scan"; text: "Region"; onClicked: Capture.screenshot(true) }
            PickerButton { s: window.s; icon: "monitor"; text: "Screen"; onClicked: Capture.screenshot(false) }

            Rectangle {
                Layout.leftMargin: 6 * window.s
                Layout.rightMargin: 6 * window.s
                implicitWidth: 1
                implicitHeight: 40 * window.s
                color: Theme.withAlpha(Theme.text, 0.15)
            }

            PickerButton { s: window.s; icon: "scan"; text: "Record Region"; record: true; onClicked: Capture.record(true) }
            PickerButton { s: window.s; icon: "monitor"; text: "Record Screen"; record: true; onClicked: Capture.record(false) }
        }
    }
}

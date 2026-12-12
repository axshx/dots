import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

RowLayout {
    id: root

    property bool open: false
    property real s: 1

    spacing: 2

    Repeater {
        model: SystemTray.items

        Item {
            id: item

            required property SystemTrayItem modelData

            // fans out from the chevron: each icon grows its slot and fades in
            property real shown: root.open ? 1 : 0
            Behavior on shown { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }

            visible: shown > 0.01
            implicitWidth: 26 * root.s * shown
            implicitHeight: 24 * root.s
            opacity: Math.min(1, shown)
            clip: true

            IconImage {
                anchors.centerIn: parent
                implicitSize: Math.round(16 * root.s)
                source: item.modelData.icon
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton && !item.modelData.onlyMenu)
                        item.modelData.activate();
                    else if (item.modelData.hasMenu)
                        menu.toggle();
                }
            }

            TrayMenu {
                id: menu
                target: item
                s: root.s
                menu: item.modelData.menu
            }
        }
    }

    BarButton {
        s: root.s
        visible: SystemTray.items.values.length > 0
        icon: root.open ? "chevron-right" : "chevron-left"
        onClicked: root.open = !root.open
    }
}

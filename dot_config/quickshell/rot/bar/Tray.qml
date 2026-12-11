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

            visible: root.open
            implicitWidth: 26 * root.s
            implicitHeight: 24 * root.s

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
                        menu.open();
                }
            }

            QsMenuAnchor {
                id: menu
                menu: item.modelData.menu
                anchor.item: item
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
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

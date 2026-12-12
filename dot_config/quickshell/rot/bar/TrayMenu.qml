import QtQuick
import QtQuick.Layouts
import Quickshell
import qs

// a tray app's menu drawn like the other popovers; submenus open in place with a back row
Popover {
    id: root

    property QsMenuHandle menu
    property var submenus: []

    contentWidth: 220
    onVisibleChanged: if (!visible) submenus = []

    // only holds the menu while open, so apps that rebuild it on opening get the chance
    QsMenuOpener {
        id: opener
        menu: !root.visible ? null : root.submenus.length ? root.submenus[root.submenus.length - 1] : root.menu
    }

    Card {
        s: root.s

        MenuItem {
            visible: root.submenus.length > 0
            s: root.s
            icon: "chevron-left"
            text: "Back"
            onClicked: root.submenus = root.submenus.slice(0, -1)
        }

        Repeater {
            model: opener.children

            Item {
                id: entry

                required property QsMenuEntry modelData

                Layout.fillWidth: true
                implicitHeight: modelData.isSeparator ? 9 * root.s : item.implicitHeight

                Rectangle {
                    visible: entry.modelData.isSeparator
                    anchors.centerIn: parent
                    width: parent.width - 16 * root.s
                    height: 1
                    color: Theme.withAlpha(Theme.text, 0.1)
                }

                MenuItem {
                    id: item

                    visible: !entry.modelData.isSeparator
                    width: parent.width
                    s: root.s
                    // dbusmenu marks keyboard mnemonics with an underscore
                    text: entry.modelData.text.replace(/_(.)/g, "$1")
                    checked: entry.modelData.checkState === Qt.Checked
                    detail: entry.modelData.hasChildren ? "›" : ""
                    enabled: entry.modelData.enabled
                    opacity: enabled ? 1 : 0.4
                    onClicked: {
                        if (entry.modelData.hasChildren) {
                            root.submenus = root.submenus.concat([entry.modelData]);
                        } else {
                            entry.modelData.triggered();
                            root.visible = false;
                        }
                    }
                }
            }
        }
    }
}

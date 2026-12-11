import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs
import qs.bar

Scope {
    id: root

    readonly property AuthFlow flow: agent.flow

    PolkitAgent { id: agent }

    PanelWindow {
        id: window

        readonly property real s: Config.scaleFor(screen?.name ?? "")

        visible: agent.isActive
        screen: Quickshell.screens.find(sc => sc.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rot-polkit"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: Qt.rgba(0, 0, 0, 0.35)

        onVisibleChanged: {
            input.text = "";
            if (visible)
                input.forceActiveFocus();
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

            anchors.centerIn: parent
            width: 340 * window.s
            height: column.implicitHeight + 40 * window.s
            radius: Theme.radius + 8
            color: Theme.withAlpha(Theme.bg, 0.92)

            ColumnLayout {
                id: column
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 * window.s }
                spacing: 12 * window.s

                Badge {
                    Layout.alignment: Qt.AlignHCenter
                    s: window.s
                    diameter: 44
                    icon: "lock"
                }

                Title {
                    Layout.alignment: Qt.AlignHCenter
                    s: window.s
                    text: "Authentication Required"
                }

                Label {
                    Layout.fillWidth: true
                    s: window.s
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    elide: Text.ElideNone
                    color: Theme.subtext
                    text: root.flow?.message ?? ""
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 4 * window.s
                    implicitHeight: 34 * window.s
                    radius: Theme.radius
                    color: Theme.withAlpha(Theme.text, 0.09)
                    border.width: 1
                    border.color: root.flow?.failed ? Theme.error : Theme.withAlpha(Theme.text, input.activeFocus ? 0.25 : 0.1)

                    TextInput {
                        id: input

                        anchors { fill: parent; leftMargin: 12 * window.s; rightMargin: 12 * window.s }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: root.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Math.round(Theme.fontSize * window.s)
                        readOnly: !(root.flow?.isResponseRequired ?? false)
                        onAccepted: {
                            root.flow.submit(text);
                            text = "";
                        }
                        Keys.onEscapePressed: root.flow.cancelAuthenticationRequest()

                        Label {
                            visible: !input.text
                            anchors.verticalCenter: parent.verticalCenter
                            s: window.s
                            color: Theme.subtext
                            text: (root.flow?.inputPrompt ?? "").replace(/:\s*$/, "") || "Password"
                        }
                    }
                }

                Caption {
                    visible: text !== ""
                    Layout.fillWidth: true
                    s: window.s
                    wrapMode: Text.Wrap
                    color: root.flow?.supplementaryIsError || root.flow?.failed ? Theme.error : Theme.subtext
                    text: root.flow?.supplementaryMessage || (root.flow?.failed ? "Incorrect password" : "")
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4 * window.s
                    spacing: 10 * window.s

                    DialogButton { s: window.s; text: "Cancel"; onClicked: root.flow.cancelAuthenticationRequest() }
                    DialogButton { s: window.s; text: "Authenticate"; primary: true; onClicked: input.accepted() }
                }
            }
        }
    }
}

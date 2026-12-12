import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs

// one scanned network; a secured one that isn't saved asks for its password inline
ColumnLayout {
    id: root

    required property WifiNetwork network
    property real s: 1
    property bool asking: false
    property string error: ""
    readonly property bool secured: network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe

    Layout.fillWidth: true
    spacing: 8 * s

    function activate() {
        error = "";
        if (network.connected)
            network.disconnect();
        else if (network.known || !secured)
            network.connect();
        else
            asking = !asking;
    }

    Connections {
        target: root.network

        // a saved network that fails for secrets has a stale password, so ask for a new one
        function onConnectionFailed(reason) {
            const secrets = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout;
            root.error = secrets ? "Wrong password" : "Couldn't connect";
            if (secrets && root.secured)
                root.asking = true;
        }

        function onConnectedChanged() {
            if (root.network.connected) {
                root.asking = false;
                root.error = "";
            }
        }
    }

    onAskingChanged: if (asking) input.forceActiveFocus()

    Item {
        Layout.fillWidth: true
        implicitHeight: 36 * root.s

        Rectangle {
            anchors { fill: parent; margins: -6 * root.s }
            radius: Theme.radius
            color: Theme.withAlpha(Theme.text, 0.07)
            opacity: mouse.containsMouse || forget.containsMouse ? 1 : 0
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.activate()
        }

        RowLayout {
            anchors.fill: parent
            spacing: 10 * root.s

            Badge {
                s: root.s
                active: root.network.connected
                icon: root.network.signalStrength > 0.66 ? "wifi" : root.network.signalStrength > 0.33 ? "wifi-high" : "wifi-low"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1 * root.s

                Title {
                    s: root.s
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.network.name
                }

                Caption {
                    s: root.s
                    visible: text !== ""
                    Layout.fillWidth: true
                    color: root.error ? Theme.error : Theme.subtext
                    text: root.network.stateChanging ? (root.network.connected ? "Disconnecting…" : "Connecting…")
                        : root.network.connected ? "Connected"
                        : root.error || (root.network.known ? "Saved" : "")
                }
            }

            Icon {
                visible: root.secured && !root.network.known
                name: "lock"
                size: Math.round(13 * root.s)
                color: Theme.subtext
            }

            Icon {
                visible: root.network.known && (mouse.containsMouse || forget.containsMouse)
                name: "x"
                size: Math.round(15 * root.s)
                color: forget.containsMouse ? Theme.text : Theme.subtext

                MouseArea {
                    id: forget
                    anchors { fill: parent; margins: -6 * root.s }
                    hoverEnabled: true
                    onClicked: root.network.forget()
                }
            }
        }
    }

    Rectangle {
        visible: root.asking
        Layout.fillWidth: true
        implicitHeight: 32 * root.s
        radius: Theme.radius
        color: Theme.withAlpha(Theme.text, 0.09)
        border.width: 1
        border.color: Theme.withAlpha(Theme.text, input.activeFocus ? 0.25 : 0.1)

        TextInput {
            id: input

            anchors { fill: parent; leftMargin: 12 * root.s; rightMargin: 12 * root.s }
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            clip: true
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Math.round(Theme.fontSize * root.s)
            onAccepted: {
                root.error = "";
                root.network.connectWithPsk(text);
                text = "";
            }
            Keys.onEscapePressed: root.asking = false

            Label {
                visible: !input.text
                anchors.verticalCenter: parent.verticalCenter
                s: root.s
                color: Theme.subtext
                text: "Password"
            }
        }
    }
}

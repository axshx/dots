import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Quickshell.Networking
import qs

BarButton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property WifiDevice wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiUsable: wifi !== null && Networking.wifiHardwareEnabled
    readonly property string wifiName: wifi?.networks.values.find(n => n.connected)?.name ?? ""
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property var btConnected: adapter?.devices.values.filter(d => d.connected) ?? []

    icon: "sliders-horizontal"
    onClicked: popover.toggle()

    Popover {
        id: popover
        target: root
        s: root.s
        contentWidth: 340

        RowLayout {
            Layout.fillWidth: true
            spacing: 12 * root.s

            Card {
                s: root.s
                Layout.preferredWidth: 1
                Layout.fillHeight: true

                // ethernet has nothing to toggle, so it only shows when there's no wifi card
                ToggleRow {
                    s: root.s
                    icon: root.wifi === null ? "ethernet-port" : Networking.wifiEnabled ? "wifi" : "wifi-off"
                    active: root.wifi === null ? root.wired : root.wifiUsable && Networking.wifiEnabled
                    title: root.wifi === null ? "Ethernet" : "Wi-Fi"
                    caption: root.wifi === null ? (root.wired ? "Connected" : "Not connected")
                        : !Networking.wifiEnabled ? "Off" : root.wifiName || "On"
                    clickable: root.wifiUsable
                    onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                }

                ToggleRow {
                    visible: root.adapter !== null
                    s: root.s
                    icon: root.adapter?.enabled ? "bluetooth" : "bluetooth-off"
                    active: root.adapter?.enabled ?? false
                    title: "Bluetooth"
                    caption: !root.adapter?.enabled ? "Off" : root.btConnected.length ? root.btConnected[0].name : "On"
                    onClicked: root.adapter.enabled = !root.adapter.enabled
                }
            }

            ColumnLayout {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                spacing: 12 * root.s

                Card {
                    s: root.s
                    Layout.fillHeight: true

                    ToggleRow {
                        s: root.s
                        icon: Notifs.dnd ? "bell-off" : "bell"
                        active: Notifs.dnd
                        title: "Do Not Disturb"
                        caption: Notifs.dnd ? "On" : "Off"
                        onClicked: Notifs.toggleDnd()
                    }
                }

                Card {
                    s: root.s
                    Layout.fillHeight: true

                    ToggleRow {
                        s: root.s
                        icon: "scan"
                        active: Capture.recording
                        title: "Screen Capture"
                        caption: Capture.recording ? "Recording" : "Screenshot or record"
                        onClicked: {
                            popover.visible = false;
                            Capture.toggle();
                        }
                    }
                }
            }
        }

        DisplayCard { s: root.s; active: popover.visible }

        SoundCard { s: root.s }
    }
}

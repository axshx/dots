import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs

BarButton {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)

    visible: adapter !== null
    icon: !adapter?.enabled ? "bluetooth-off" : connected ? "bluetooth-connected" : "bluetooth"

    onClicked: popover.toggle()

    Popover {
        id: popover
        target: root
        s: root.s

        Card {
            s: root.s

            RowLayout {
                Layout.fillWidth: true
                Title { s: root.s; text: "Bluetooth"; Layout.fillWidth: true }
                Toggle {
                    s: root.s
                    checked: root.adapter?.enabled ?? false
                    onToggled: root.adapter.enabled = !root.adapter.enabled
                }
            }

            Repeater {
                model: root.adapter?.enabled
                    ? root.adapter.devices.values.filter(d => d.paired).sort((a, b) => b.connected - a.connected)
                    : []

                ToggleRow {
                    required property BluetoothDevice modelData
                    s: root.s
                    icon: "bluetooth"
                    active: modelData.connected
                    title: modelData.name
                    caption: (modelData.connected ? "Connected" : "Not connected")
                        + (modelData.batteryAvailable ? "  ·  " + Math.round(modelData.battery * 100) + "%" : "")
                    onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
                }
            }
        }
    }
}

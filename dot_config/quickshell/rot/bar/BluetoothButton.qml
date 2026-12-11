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

        RowLayout {
            Layout.fillWidth: true

            Label { s: root.s; text: "Bluetooth"; font.weight: Font.DemiBold; Layout.fillWidth: true }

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

            MenuItem {
                required property BluetoothDevice modelData
                s: root.s
                icon: "bluetooth"
                text: modelData.name
                detail: modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : ""
                checked: modelData.connected
                onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
            }
        }
    }
}

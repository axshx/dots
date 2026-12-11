import QtQuick
import Quickshell.Bluetooth
import qs

BarButton {
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)

    visible: adapter !== null
    icon: !adapter?.enabled ? "bluetooth-off" : connected ? "bluetooth-connected" : "bluetooth"
}

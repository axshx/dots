import QtQuick
import Quickshell.Networking
import qs

BarButton {
    readonly property var devices: Networking.devices.values
    readonly property bool wired: devices.some(d => d.type === DeviceType.Wired && d.connected)
    readonly property bool wifi: devices.some(d => d.type === DeviceType.Wifi && d.connected)

    icon: wired ? "ethernet-port" : wifi ? "wifi" : "wifi-off"
}

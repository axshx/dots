import QtQuick
import Quickshell.Io
import Quickshell.Networking
import qs

BarButton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property WifiDevice wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiUsable: wifi !== null && Networking.wifiEnabled && Networking.wifiHardwareEnabled
    property string ip: ""
    property string speed: ""

    icon: wired ? "ethernet-port" : wifi?.connected ? "wifi" : "wifi-off"

    onClicked: popover.toggle()

    Process {
        id: info
        // speed first: it's always present, the ipv4 address may not be
        command: ["sh", "-c", "echo $(cat /sys/class/net/\"$1\"/speed) $(ip -4 -br addr show dev \"$1\" | awk '{print $3}' | cut -d/ -f1)", "sh", root.wired?.name ?? ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const [speed, ip] = text.trim().split(" ");
                root.speed = speed ? speed + " Mb/s" : "";
                root.ip = ip ?? "";
            }
        }
    }

    Popover {
        id: popover
        target: root
        s: root.s

        onVisibleChanged: {
            if (visible && root.wired)
                info.running = true;
            if (root.wifiUsable)
                root.wifi.scannerEnabled = visible;
        }

        Card {
            s: root.s

            Title { s: root.s; text: "Network" }

            ToggleRow {
                visible: root.wired !== null
                s: root.s
                clickable: false
                icon: "ethernet-port"
                active: true
                title: "Ethernet"
                caption: [root.speed, root.ip].filter(x => x).join("  ·  ")
            }

            Repeater {
                model: root.wifiUsable ? root.wifi.networks.values.slice().sort((a, b) => b.connected - a.connected) : []

                ToggleRow {
                    required property Network modelData
                    s: root.s
                    icon: "wifi"
                    active: modelData.connected
                    title: modelData.name
                    caption: modelData.connected ? "Connected" : ""
                    onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
                }
            }
        }
    }
}

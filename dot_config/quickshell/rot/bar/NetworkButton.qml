import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs

BarButton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property NetworkDevice wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property WifiDevice wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wifiUsable: wifi !== null && Networking.wifiEnabled && Networking.wifiHardwareEnabled
    // connected first, then saved, then strongest; hidden networks have no name
    readonly property var networks: wifiUsable ? wifi.networks.values.filter(n => n.name).sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength) : []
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

        onVisibleChanged: if (visible && root.wired) info.running = true

        // follows the wifi toggle too, so turning wifi on with the popover open starts a scan
        Binding {
            when: root.wifi !== null
            target: root.wifi
            property: "scannerEnabled"
            value: popover.visible && root.wifiUsable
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

            ToggleRow {
                visible: root.wifi !== null
                s: root.s
                icon: Networking.wifiEnabled ? "wifi" : "wifi-off"
                active: Networking.wifiEnabled
                title: "Wi-Fi"
                caption: !Networking.wifiHardwareEnabled ? "Blocked by hardware switch" : ""
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }

            Caption {
                visible: root.wifiUsable && root.networks.length === 0
                s: root.s
                text: "Searching…"
            }

            Repeater {
                // a plain array would rebuild every row on each scan update, closing an open password field
                model: ScriptModel { values: root.networks }

                WifiRow {
                    required property WifiNetwork modelData
                    network: modelData
                    s: root.s
                }
            }
        }
    }
}

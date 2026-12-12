import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs

ColumnLayout {
    id: root

    required property var display
    property real s: 1
    property bool active: false
    property real value: 0
    property int max: 100
    property real pending: -1

    Layout.fillWidth: true
    spacing: 4 * s

    // read once up front so opening shows a value right away, then refresh on each open
    Component.onCompleted: getter.running = true

    // starting ddcutil freezes the shell for a moment, so let the panel finish opening first
    Timer { interval: 300; running: root.active; onTriggered: getter.running = true }

    // ddc writes take a few hundred ms, so drags send only the latest value once the previous write is done
    function set(v) {
        value = v;
        pending = v;
        if (!setter.running)
            send();
    }

    function send() {
        setter.command = ["ddcutil", "--bus", display.bus, "setvcp", "10", String(Math.round(pending * max)), "--noverify"];
        pending = -1;
        setter.running = true;
    }

    Process {
        id: getter
        command: ["ddcutil", "--bus", root.display.bus, "getvcp", "10", "--brief"]
        stdout: StdioCollector {
            // VCP 10 C <current> <max>
            onStreamFinished: {
                const f = text.trim().split(" ");
                // a read that lands mid-drag would snap the slider back to the old value
                if (f.length === 5 && !setter.running && root.pending < 0) {
                    root.max = parseInt(f[4]);
                    root.value = parseInt(f[3]) / root.max;
                }
            }
        }
    }

    Process {
        id: setter
        onExited: if (root.pending >= 0) root.send()
    }

    RowLayout {
        Layout.fillWidth: true
        Caption { s: root.s; text: root.display.model; Layout.fillWidth: true }
        Caption { s: root.s; text: Math.round(root.value * 100) + "%" }
    }

    Slider {
        s: root.s
        lowIcon: "sun-dim"
        highIcon: "sun"
        value: root.value
        onMoved: v => root.set(v)
    }
}

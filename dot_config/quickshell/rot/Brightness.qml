pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // one entry per ddc monitor: { output, model, bus }
    property var displays: []

    function parse(text) {
        const found = [];
        for (const block of text.split("Display ").slice(1)) {
            const bus = block.match(/\/dev\/i2c-(\d+)/);
            const output = block.match(/DRM connector:\s+card\d+-(\S+)/);
            const model = block.match(/Monitor:\s+[^:]*:([^:]*):/);
            if (bus && output)
                found.push({ output: output[1], model: model ? model[1] : output[1], bus: bus[1] });
        }
        return found;
    }

    Process {
        running: true
        command: ["ddcutil", "detect", "--brief"]
        stdout: StdioCollector {
            onStreamFinished: root.displays = root.parse(text)
        }
    }
}

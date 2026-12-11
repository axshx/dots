pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property string wallpaper: expand(adapter.wallpaper)
    readonly property bool sounds: adapter.sounds
    // minutes in config, seconds here
    readonly property int lockAfter: adapter.lockMinutes * 60
    readonly property int screensOffAfter: adapter.screensOffMinutes * 60

    function scaleFor(output) {
        return adapter.scale[output] ?? 1;
    }

    function expand(path) {
        return path.startsWith("~/") ? Quickshell.env("HOME") + path.slice(1) : path;
    }

    FileView {
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: adapter
            property string wallpaper: ""
            property var scale: ({})
            property bool sounds: true
            property real lockMinutes: 10
            property real screensOffMinutes: 15
        }
    }
}

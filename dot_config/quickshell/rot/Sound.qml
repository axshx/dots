pragma Singleton
import QtQuick
import Quickshell
import qs

Singleton {
    readonly property var fallback: ({
        "volume": "audio-volume-change",
        "notification": "message-new-instant",
        "screenshot": "screen-capture",
        "record-start": "device-added",
        "record-stop": "device-removed"
    })

    // sounds/<name>.* in the shell dir wins over the freedesktop theme
    function play(name) {
        if (!Config.sounds)
            return;
        Quickshell.execDetached(["sh", "-c", 'for f in "$1"/"$2".*; do [ -e "$f" ] && exec pw-play "$f"; done; exec pw-play "$3"', "sh",
            Quickshell.shellPath("sounds"), name, "/usr/share/sounds/freedesktop/stereo/" + fallback[name] + ".oga"]);
    }
}

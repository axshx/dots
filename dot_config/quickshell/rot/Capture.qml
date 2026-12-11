pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs

Singleton {
    id: root

    property bool pickerOpen: false
    // the monitor full-screen captures use, picked when the picker opens
    property string output: ""
    property bool recording: false
    property real startedAt: 0
    // a region recording's area in global coordinates, null for full screen
    property var region: null
    readonly property string slurpColor: Theme.accent.toString().slice(1) + "ff"

    function toggle() {
        if (recording) {
            stop();
        } else if (pickerOpen) {
            pickerOpen = false;
        } else {
            output = Hyprland.focusedMonitor?.name ?? "";
            pickerOpen = true;
        }
    }

    // slurp reads preset boxes from stdin when it isn't a terminal, so it gets /dev/null
    function screenshot(region) {
        pickerOpen = false;
        shot.command = ["sh", "-c", `
            mkdir -p "$1"
            f="$1/Screenshot_$(date +%Y-%m-%d_%H-%M-%S).png"
            if [ "$2" = region ]; then
                g=$(slurp -b 00000055 -c "$4" -w 2 < /dev/null) || exit 1
                grim -g "$g" "$f"
            else
                # let the picker close before grabbing the screen
                sleep 0.2
                grim -o "$3" "$f"
            fi || exit 1
            wl-copy --type image/png < "$f"
            echo "$f"`, "sh", Quickshell.env("HOME") + "/Pictures/Screenshots", region ? "region" : "screen", output, slurpColor];
        shot.running = true;
    }

    function record(region) {
        pickerOpen = false;
        recorder.command = ["sh", "-c", `
            mkdir -p "$1"
            f="$1/Recording_$(date +%Y-%m-%d_%H-%M-%S).mp4"
            if [ "$2" = region ]; then
                g=$(slurp -b 00000055 -c "$4" -w 2 -f "%wx%h+%x+%y" < /dev/null) || exit 1
                set -- -w region -region "$g"
            else
                set -- -w "$3"
            fi
            printf '%s\t%s\n' "$f" "$g"
            exec gpu-screen-recorder "$@" -f 60 -o "$f"`, "sh", Quickshell.env("HOME") + "/Videos/Recordings", region ? "region" : "screen", output, slurpColor];
        recorder.running = true;
    }

    function stop() {
        recorder.signal(2);
    }

    IpcHandler {
        target: "capture"
        function toggle(): void { root.toggle(); }
    }

    Process {
        id: shot
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim();
                if (!f)
                    return;
                Sound.play("screenshot");
                Quickshell.execDetached(["sh", "-c", `
                    a=$(notify-send -a Screenshot -i "$1" -A default=Edit "Screenshot saved" "Copied to clipboard")
                    [ "$a" = default ] && satty --filename "$1" --output-filename "$1" --copy-command wl-copy`, "sh", f]);
            }
        }
    }

    // the script prints the file name and region right before gpu-screen-recorder takes over the process
    Process {
        id: recorder

        property string file: ""

        stdout: SplitParser {
            onRead: line => {
                // later lines come from gpu-screen-recorder itself
                if (root.recording)
                    return;
                const [file, geometry] = line.split("\t");
                const g = geometry.match(/(\d+)x(\d+)\+(-?\d+)\+(-?\d+)/);
                root.region = g ? { width: +g[1], height: +g[2], x: +g[3], y: +g[4] } : null;
                recorder.file = file;
                root.startedAt = Date.now();
                root.recording = true;
                Sound.play("record-start");
            }
        }

        onExited: {
            if (!root.recording)
                return;
            root.recording = false;
            Sound.play("record-stop");
            Quickshell.execDetached(["sh", "-c", `
                [ -s "$1" ] || { notify-send -a "Screen Recording" "Recording failed"; exit; }
                a=$(notify-send -a "Screen Recording" -i video-x-generic -A default=Open "Recording saved" "$(basename "$1")")
                [ "$a" = default ] && xdg-open "$1"`, "sh", file]);
        }
    }
}

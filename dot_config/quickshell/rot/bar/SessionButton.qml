import QtQuick
import Quickshell
import qs

BarButton {
    id: root

    function run(command) {
        popover.visible = false;
        Quickshell.execDetached(["sh", "-c", command]);
    }

    icon: "flame"
    onClicked: popover.toggle()

    Popover {
        id: popover
        target: root
        s: root.s
        contentWidth: 180

        Card {
            s: root.s

            MenuItem {
                s: root.s
                icon: "lock"
                text: "Lock Screen"
                onClicked: {
                    popover.visible = false;
                    Lock.lock();
                }
            }
            // locks first so the screen is already covered when the machine wakes
            MenuItem {
                s: root.s
                icon: "moon"
                text: "Suspend"
                onClicked: {
                    Lock.lock();
                    root.run("sleep 1; systemctl suspend");
                }
            }
            MenuItem { s: root.s; icon: "log-out"; text: "Log Out"; onClicked: root.run("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'") }
            MenuItem { s: root.s; icon: "rotate-ccw"; text: "Restart"; onClicked: root.run("systemctl reboot") }
            MenuItem { s: root.s; icon: "power"; text: "Shut Down"; onClicked: root.run("systemctl poweroff") }
        }
    }
}

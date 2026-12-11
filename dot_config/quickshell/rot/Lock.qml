pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs

Singleton {
    id: root

    property alias locked: kept.locked
    property bool busy: false
    property string message: ""
    // bumped on every failed attempt so password fields can clear
    property int failures: 0
    property string pending: ""

    function lock() {
        locked = true;
    }

    function submit(password) {
        if (busy || !password)
            return;
        pending = password;
        busy = true;
        message = "";
        pam.start();
    }

    function screens(on) {
        Quickshell.execDetached(["hyprctl", "dispatch", `hl.dsp.dpms({ action = "${on ? "on" : "off"}" })`]);
    }

    // a reload must never drop the lock
    PersistentProperties {
        id: kept
        reloadableId: "lock"
        property bool locked: false
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.lock(); }
    }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellPath("pam")
        config: "lock"

        onResponseRequiredChanged: {
            if (responseRequired)
                respond(root.pending);
        }

        onCompleted: result => {
            root.busy = false;
            root.pending = "";
            if (result === PamResult.Success) {
                root.locked = false;
                root.message = "";
            } else {
                root.message = "Incorrect password";
                root.failures++;
            }
        }

        onError: () => {
            root.busy = false;
            root.pending = "";
            root.message = "Couldn't check the password";
            root.failures++;
        }
    }

    IdleMonitor {
        timeout: Config.lockAfter
        onIsIdleChanged: if (isIdle) root.lock()
    }

    IdleMonitor {
        timeout: Config.screensOffAfter
        onIsIdleChanged: root.screens(!isIdle)
    }
}

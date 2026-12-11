import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

WlSessionLock {
    locked: Lock.locked
    // the compositor can refuse or end the lock; keep the shell's state honest
    onLockedChanged: if (!locked) Lock.locked = false

    WlSessionLockSurface {
        id: surface

        color: Theme.bg

        LockContent {
            anchors.fill: parent
            s: Config.scaleFor(surface.screen?.name ?? "")
        }
    }
}

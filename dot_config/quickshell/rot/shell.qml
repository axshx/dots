import Quickshell
import qs
import qs.bar
import qs.capture
import qs.launcher
import qs.lock
import qs.notifs
import qs.polkit

ShellRoot {
    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Osd {}

    Launcher {}

    LockScreen {}

    PolkitDialog {}

    Picker {}

    Variants {
        model: Quickshell.screens
        RegionFrame {}
    }

    Variants {
        model: Quickshell.screens
        Banners {}
    }
}

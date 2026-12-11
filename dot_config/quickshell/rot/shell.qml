import Quickshell
import qs
import qs.bar
import qs.launcher
import qs.notifs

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

    Variants {
        model: Quickshell.screens
        Banners {}
    }
}

import Quickshell
import qs
import qs.bar
import qs.launcher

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
}

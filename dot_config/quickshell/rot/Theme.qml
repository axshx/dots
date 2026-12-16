pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var ansi: ["#000000", "#cc0000", "#00cc00", "#cccc00", "#0000cc", "#cc00cc", "#00cccc", "#cccccc",
                        "#555555", "#ff5555", "#55ff55", "#ffff55", "#5555ff", "#ff55ff", "#55ffff", "#ffffff"]
    property color background: "#1c1b19"
    property color foreground: "#d8d0c0"
    // a role is either a palette index or a hex color
    property var roles: ({ accent: 7, error: 1, success: 2, warning: 3 })

    readonly property color bg: background
    readonly property color surface: Qt.tint(background, withAlpha(foreground, 0.06))
    readonly property color surfaceHigh: Qt.tint(background, withAlpha(foreground, 0.12))
    // translucent fill for the bar and floating panels, blurred by hyprland
    readonly property color glass: withAlpha(background, 0.62)
    // hairline around the bar and floating panels
    readonly property color line: withAlpha(foreground, 0.13)
    readonly property color text: foreground
    readonly property color subtext: Qt.tint(foreground, withAlpha(background, 0.45))
    readonly property color accent: role("accent")
    readonly property color error: role("error")
    readonly property color success: role("success")
    readonly property color warning: role("warning")

    readonly property string font: "Noto Sans"
    readonly property int fontSize: 14
    // match hyprland decoration:rounding
    readonly property int radius: 10
    // hyprland draws window borders at gaps_out + gaps_in from the screen edge
    readonly property int edge: 25
    // match hyprland general:gaps_out, the gap between the bar and the windows below it
    readonly property int top: 20

    // spatial is for things that move or resize, effects for fades and colors
    readonly property var spatial: [0.23, 1, 0.32, 1, 1, 1]
    readonly property var effects: [0.34, 0.8, 0.34, 1, 1, 1]
    readonly property var exit: [0.3, 0, 0.8, 0.15, 1, 1]

    function withAlpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function role(name) {
        const v = roles[name];
        return typeof v === "string" ? v : ansi[v];
    }

    function parse(src) {
        const ansi = root.ansi.slice();
        const roles = { accent: 7, error: 1, success: 2, warning: 3 };
        for (const raw of src.split("\n")) {
            const line = raw.trim();
            const eq = line.indexOf("=");
            if (line.startsWith("#") || eq < 0)
                continue;
            const key = line.slice(0, eq).trim();
            const value = line.slice(eq + 1).trim();
            if (key === "palette") {
                // palette = 4=#7890a0
                const [i, c] = value.split("=");
                ansi[parseInt(i)] = c.trim();
            } else if (key === "background") {
                root.background = value;
            } else if (key === "foreground") {
                root.foreground = value;
            } else if (key in roles) {
                roles[key] = value.startsWith("#") ? value : parseInt(value);
            }
        }
        root.ansi = ansi;
        root.roles = roles;
    }

    FileView {
        path: Quickshell.shellPath("colors.conf")
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.parse(text())
    }
}

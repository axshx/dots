import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs

Scope {
    id: root

    property bool open: false
    property bool clipboard: false
    property string query: ""
    property int selected: 0
    property var clips: []
    property ShellScreen openOn: null
    // last pointer position in window coords; rows only take the selection when it really moves
    property var pointer: null
    readonly property string stateDir: Quickshell.env("HOME") + "/.local/state/rot"
    readonly property string clipDir: Quickshell.env("XDG_RUNTIME_DIR") + "/rot/clip"
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property var results: clipboard ? clipResults(query) : appResults(query)

    onResultsChanged: selected = results.findIndex(r => r.kind !== "header")

    // moves the selection by one result, skipping section labels
    function step(dir) {
        let i = selected + dir;
        while (results[i]?.kind === "header")
            i += dir;
        if (i >= 0 && i < results.length) {
            selected = i;
            // only keys scroll the list; hover selects too, and scrolling to it would fight the wheel
            list.positionViewAtIndex(i, ListView.Contain);
        }
    }

    function show(clip) {
        clipboard = clip;
        input.text = "";
        selected = results.findIndex(r => r.kind !== "header");
        pointer = null;
        if (!open)
            openOn = Quickshell.screens.find(sc => sc.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
        open = true;
        if (clip)
            clipList.running = true;
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open ? root.open = false : root.show(false); }
        function clipboard(): void { root.open ? root.open = false : root.show(true); }
    }

    // prefix of the name beats a word start, beats anywhere in the name, beats keywords, beats loose letters in order
    function score(app, q) {
        const name = app.name.toLowerCase();
        if (name.startsWith(q))
            return 100;
        if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            return 80;
        if (name.includes(q))
            return 60;
        if ((app.genericName + " " + app.keywords.join(" ") + " " + app.comment).toLowerCase().includes(q))
            return 40;
        let i = 0;
        for (const c of name)
            if (c === q[i])
                i++;
        return i === q.length ? 20 : -1;
    }

    function calc(q) {
        // digits and operators only, and at least one operator after a number
        if (!/^[\d\s.+\-*/%^()]+$/.test(q) || !/[\d)]\s*[+\-*/%^]/.test(q))
            return null;
        try {
            const v = Function('"use strict"; return (' + q.replace(/\^/g, "**") + ");")();
            return Number.isFinite(v) ? String(+v.toPrecision(12)) : null;
        } catch (e) {
            return null;
        }
    }

    function appResults(query) {
        const q = query.trim().toLowerCase();
        const counts = usage.counts;
        const out = [];
        const value = calc(q);
        if (value !== null)
            out.push({ kind: "calc", title: value, caption: "Copy result", icon: "calculator", value: value });
        const row = a => ({ kind: "app", title: a.name, caption: a.genericName || a.comment, icon: a.icon, app: a });
        if (!q) {
            const frequent = apps.filter(a => counts[a.id]).sort((a, b) => counts[b.id] - counts[a.id]).slice(0, 8);
            if (frequent.length)
                out.push({ kind: "header", title: "Frequently Used" }, ...frequent.map(row));
            out.push({ kind: "header", title: "All Apps" });
            return out.concat(apps.slice().sort((a, b) => a.name.localeCompare(b.name)).map(row));
        }
        if (q.startsWith("clip"))
            out.push({ kind: "mode", title: "Clipboard History", caption: "Search copied text and images", icon: "clipboard" });
        const ranked = apps.map(a => ({ a: a, s: score(a, q) })).filter(x => x.s >= 0);
        for (const x of ranked)
            x.s += 8 * Math.log2(1 + (counts[x.a.id] ?? 0));
        ranked.sort((x, y) => y.s - x.s);
        return out.concat(ranked.slice(0, 8).map(x => row(x.a)));
    }

    function clipResults(query) {
        const q = query.trim().toLowerCase();
        return clips.filter(c => !q || (c.text && c.text.toLowerCase().includes(q))).slice(0, 30)
            .map(c => c.image
                ? { kind: "clip", title: "Image", caption: "", image: c.image, id: c.id }
                : { kind: "clip", title: c.text, caption: "", icon: "clipboard", id: c.id });
    }

    function activate(item) {
        if (!item)
            return;
        if (item.kind === "mode") {
            show(true);
            return;
        }
        open = false;
        if (item.kind === "app") {
            usage.counts = Object.assign({}, usage.counts, { [item.app.id]: (usage.counts[item.app.id] ?? 0) + 1 });
            usageFile.writeAdapter();
            item.app.execute();
        } else if (item.kind === "calc") {
            Quickshell.execDetached(["wl-copy", item.value]);
        } else if (item.kind === "clip") {
            Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "sh", item.id]);
        }
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", stateDir])

    FileView {
        id: usageFile
        path: root.stateDir + "/launcher.json"
        printErrors: false

        JsonAdapter {
            id: usage
            property var counts: ({})
        }
    }

    // images are decoded once into the runtime dir so rows can show thumbnails;
    // browsers copy an <img> html line next to the image itself, which is skipped
    Process {
        id: clipList
        command: ["sh", "-c", `
            mkdir -p "$1"
            cliphist list | head -n 60 | while IFS="$(printf '\\t')" read -r id preview; do
                case "$preview" in
                    "<img "*) ;;
                    "[[ binary data"*) f="$1/$id"; [ -s "$f" ] || cliphist decode "$id" > "$f"; printf '%s\\timg\\t%s\\n' "$id" "$f" ;;
                    *) printf '%s\\ttxt\\t%s\\n' "$id" "$preview" ;;
                esac
            done`, "sh", root.clipDir]
        stdout: StdioCollector {
            onStreamFinished: root.clips = text.split("\n").filter(l => l).map(l => {
                const [id, kind, rest] = l.split("\t");
                return kind === "img" ? { id: id, image: rest } : { id: id, text: rest };
            })
        }
    }

    PanelWindow {
        id: window

        readonly property real s: Config.scaleFor(screen?.name ?? "")

        visible: root.open
        screen: root.openOn
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "rot-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"

        onVisibleChanged: if (visible) input.forceActiveFocus()

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }

        RectangularShadow {
            anchors.fill: panel
            radius: panel.radius
            blur: 18
            offset.y: 4
            color: Qt.rgba(0, 0, 0, 0.5)
        }

        Rectangle {
            id: panel

            x: (parent.width - width) / 2
            y: parent.height * 0.22
            width: 620 * window.s
            height: column.implicitHeight + 28 * window.s
            radius: Theme.radius + 8
            color: Theme.withAlpha(Theme.bg, 0.85)

            // keeps clicks on the panel from closing it
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: column
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 * window.s }
                spacing: 10 * window.s

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 10 * window.s
                    spacing: 12 * window.s

                    Icon {
                        name: root.clipboard ? "clipboard" : "search"
                        size: Math.round(20 * window.s)
                        color: Theme.subtext
                    }

                    TextInput {
                        id: input

                        Layout.fillWidth: true
                        color: Theme.text
                        selectionColor: Theme.withAlpha(Theme.accent, 0.4)
                        font.family: Theme.font
                        font.pixelSize: Math.round(20 * window.s)
                        onTextChanged: root.query = text

                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                root.open = false;
                            } else if (event.key === Qt.Key_Down) {
                                root.step(1);
                            } else if (event.key === Qt.Key_Up) {
                                root.step(-1);
                            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                root.activate(root.results[root.selected]);
                            } else if (event.key === Qt.Key_Tab) {
                                root.show(!root.clipboard);
                            } else {
                                return;
                            }
                            event.accepted = true;
                        }

                        Label {
                            visible: !input.text
                            s: window.s
                            font.pixelSize: input.font.pixelSize
                            color: Theme.subtext
                            text: root.clipboard ? "Search clipboard" : "Search"
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    visible: list.count > 0
                    implicitHeight: Math.min(list.contentHeight, 8 * 44 * window.s)

                    ListView {
                        id: list

                        anchors.fill: parent
                        clip: true
                        model: root.results
                        currentIndex: root.selected
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: ResultRow {
                            s: window.s
                            selected: index === root.selected
                            // new rows appearing under a still cursor, or the list scrolling under it, don't count as moving
                            onHovered: p => {
                                if (root.pointer && (p.x !== root.pointer.x || p.y !== root.pointer.y))
                                    root.selected = index;
                                root.pointer = p;
                            }
                            onActivated: root.activate(modelData)
                        }
                    }

                    // qt's default wheel step is tiny, so one notch moves two rows; no buttons or hover, so rows still get those
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                        onWheel: w => {
                            const max = list.originY + list.contentHeight - list.height;
                            list.contentY = Math.max(list.originY, Math.min(max, list.contentY - w.angleDelta.y / 120 * 2 * 44 * window.s));
                        }
                    }
                }
            }
        }
    }
}

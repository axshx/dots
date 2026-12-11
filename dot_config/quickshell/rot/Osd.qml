import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import qs

Scope {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    property bool shown: false
    // the sink reports its volume once when first tracked, which isn't a change
    property bool armed: false
    property real lastTick: 0

    PwObjectTracker { objects: [root.sink] }

    Timer { running: true; interval: 1000; onTriggered: root.armed = true }
    Timer { id: hide; interval: 1500; onTriggered: root.shown = false }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumesChanged() { root.show(); }
        function onMutedChanged() { root.show(); }
    }

    function show() {
        if (!armed)
            return;
        shown = true;
        hide.restart();
        // a knob or slider fires changes faster than ticks can play
        if (Date.now() - lastTick > 90) {
            Sound.play("volume");
            lastTick = Date.now();
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window

            required property ShellScreen modelData
            readonly property real s: Config.scaleFor(modelData.name)
            readonly property bool muted: root.sink?.audio?.muted ?? false
            readonly property real volume: root.sink?.audio?.volume ?? 0

            screen: modelData
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "rot-osd"
            exclusionMode: ExclusionMode.Ignore
            anchors.bottom: true
            margins.bottom: 80 * s
            implicitWidth: 240 * s + 32
            implicitHeight: 44 * s + 32
            color: "transparent"
            mask: Region {}
            visible: pill.opacity > 0

            RectangularShadow {
                anchors.fill: pill
                radius: pill.radius
                blur: 14
                offset.y: 3
                color: Qt.rgba(0, 0, 0, 0.5)
                opacity: pill.opacity
            }

            Rectangle {
                id: pill

                anchors.centerIn: parent
                width: 240 * window.s
                height: 44 * window.s
                radius: height / 2
                color: Theme.withAlpha(Theme.bg, 0.85)
                opacity: root.shown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }

                Icon {
                    id: glyph
                    anchors.left: parent.left
                    anchors.leftMargin: 16 * window.s
                    anchors.verticalCenter: parent.verticalCenter
                    size: Math.round(18 * window.s)
                    name: window.muted ? "volume-x" : window.volume < 0.5 ? "volume-1" : "volume-2"
                }

                Rectangle {
                    anchors { left: glyph.right; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 12 * window.s; rightMargin: 20 * window.s }
                    height: 6 * window.s
                    radius: height / 2
                    color: Theme.surfaceHigh

                    Rectangle {
                        width: parent.width * (window.muted ? 0 : Math.min(window.volume, 1))
                        height: parent.height
                        radius: height / 2
                        color: Theme.accent
                    }
                }
            }
        }
    }
}

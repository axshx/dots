import QtQuick
import Quickshell.Services.Pipewire
import qs

BarButton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property var allSinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    // virtual sinks like the eq feed the real output, picking one as default routes it into itself
    readonly property var sinks: allSinks.filter(n => n.properties["node.virtual"] !== "true")

    icon: !sink?.audio || sink.audio.muted ? "volume-x"
        : volume < 0.01 ? "volume"
        : volume < 0.5 ? "volume-1"
        : "volume-2"

    onClicked: popover.toggle()

    // same cap as the volume keys
    onScrolled: delta => {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(1, volume + delta * 0.05));
    }

    // node properties stay empty until tracked
    PwObjectTracker { objects: [root.sink].concat(root.allSinks) }

    Popover {
        id: popover
        target: root
        s: root.s

        Label { s: root.s; text: "Sound"; font.weight: Font.DemiBold }

        Slider {
            s: root.s
            icon: root.icon
            value: root.volume
            onMoved: v => {
                root.sink.audio.muted = false;
                root.sink.audio.volume = v;
            }
        }

        Label { s: root.s * 0.85; subtle: true; text: "Output"; topPadding: 6 * root.s }

        Repeater {
            model: root.sinks

            MenuItem {
                required property PwNode modelData
                s: root.s
                text: modelData.description || modelData.nickname || modelData.name
                checked: modelData === root.sink
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }
    }
}

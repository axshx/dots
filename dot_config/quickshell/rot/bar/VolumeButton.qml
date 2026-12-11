import QtQuick
import Quickshell.Services.Pipewire
import qs

BarButton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0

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

    PwObjectTracker { objects: [root.sink] }

    Popover {
        id: popover
        target: root
        s: root.s

        SoundCard { s: root.s; expanded: true }
    }
}

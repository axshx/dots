import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs

Card {
    id: root

    property bool expanded: false
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true
    readonly property var allSinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    // virtual sinks like the eq feed the real output, picking one as default routes it into itself
    readonly property var sinks: allSinks.filter(n => n.properties["node.virtual"] !== "true")

    // node properties stay empty until tracked
    PwObjectTracker { objects: [root.sink].concat(root.allSinks) }

    RowLayout {
        Layout.fillWidth: true
        Title { s: root.s; text: "Sound"; Layout.fillWidth: true }
        Caption { s: root.s; text: root.muted ? "Muted" : Math.round(root.volume * 100) + "%" }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10 * root.s

        Slider {
            s: root.s
            lowIcon: root.muted ? "volume-x" : "volume"
            highIcon: "volume-2"
            value: root.volume
            onMoved: v => {
                root.sink.audio.muted = false;
                root.sink.audio.volume = v;
            }
        }

        Badge {
            s: root.s
            diameter: 24
            icon: "speaker"
            active: root.expanded

            MouseArea {
                anchors.fill: parent
                onClicked: root.expanded = !root.expanded
            }
        }
    }

    Repeater {
        model: root.expanded ? root.sinks : []

        MenuItem {
            required property PwNode modelData
            s: root.s
            text: modelData.properties["device.profile.description"] || modelData.description || modelData.name
            checked: modelData === root.sink
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }
}

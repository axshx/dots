import QtQuick
import QtQuick.Layouts
import qs

Card {
    id: root

    property bool active: false

    visible: Brightness.displays.length > 0

    Title { s: root.s; text: "Display" }

    Repeater {
        model: Brightness.displays

        DisplayRow {
            required property var modelData
            display: modelData
            s: root.s
            active: root.active
        }
    }
}

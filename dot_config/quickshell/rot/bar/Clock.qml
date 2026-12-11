import QtQuick
import Quickshell
import qs

Text {
    property real s: 1

    text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Math.round(Theme.fontSize * s)
    font.weight: Font.Medium

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

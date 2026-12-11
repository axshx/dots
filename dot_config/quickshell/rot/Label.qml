import QtQuick
import qs

Text {
    property real s: 1
    property bool subtle: false

    color: subtle ? Theme.subtext : Theme.text
    font.family: Theme.font
    font.pixelSize: Math.round(Theme.fontSize * s)
    elide: Text.ElideRight
}

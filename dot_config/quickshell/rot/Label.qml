import QtQuick
import qs

// body text; Title and Caption are the only other text styles
Text {
    property real s: 1

    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Math.round(Theme.fontSize * 0.93 * s)
    elide: Text.ElideRight
    // clipboard and app text must never render as markup
    textFormat: Text.PlainText
}

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs

// clicking the clock opens notification history
Item {
    id: root

    property real s: 1
    // one entry per app, most recent app first
    readonly property var groups: {
        const out = [];
        for (const h of Notifs.history) {
            const group = out.find(g => g.app === h.app);
            if (group)
                group.items.push(h);
            else
                out.push({ app: h.app, icon: h.icon, items: [h] });
        }
        return out;
    }

    property var expanded: ({})

    implicitWidth: text.implicitWidth + 16 * s
    implicitHeight: 24 * s

    Rectangle {
        anchors.fill: parent
        radius: 6 * root.s
        color: Theme.surfaceHigh
        opacity: mouse.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Text {
        id: text
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "ddd d MMM  HH:mm")
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Math.round(Theme.fontSize * root.s)
        font.weight: Font.Medium
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: popover.toggle()
    }

    Drop {
        id: popover
        target: root
        s: root.s
        contentWidth: 360

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4 * root.s

            Title { s: root.s; text: "Notifications"; Layout.fillWidth: true }

            Caption {
                visible: Notifs.history.length > 0
                s: root.s
                text: "Clear All"
                color: clearAll.hovered ? Theme.text : Theme.subtext
                HoverHandler { id: clearAll }
                TapHandler { onTapped: Notifs.clear() }
            }
        }

        Caption {
            visible: Notifs.history.length === 0
            Layout.fillWidth: true
            Layout.topMargin: 8 * root.s
            Layout.bottomMargin: 12 * root.s
            horizontalAlignment: Text.AlignHCenter
            s: root.s
            text: "No Notifications"
        }

        Flickable {
            visible: Notifs.history.length > 0
            Layout.fillWidth: true
            implicitHeight: Math.min(list.implicitHeight, 520 * root.s)
            contentHeight: list.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: list
                width: parent.width
                spacing: 12 * root.s

                Repeater {
                    model: root.groups

                    ColumnLayout {
                        id: group

                        required property var modelData
                        readonly property bool stacked: modelData.items.length > 1 && !root.expanded[modelData.app]

                        Layout.fillWidth: true
                        spacing: 0

                        RowLayout {
                            visible: !group.stacked && group.modelData.items.length > 1
                            Layout.fillWidth: true
                            Layout.leftMargin: 4 * root.s
                            Layout.bottomMargin: 8 * root.s

                            Caption { s: root.s; text: group.modelData.app; font.weight: Font.DemiBold; Layout.fillWidth: true }
                            Caption {
                                s: root.s
                                text: "Show Less"
                                color: less.hovered ? Theme.text : Theme.subtext
                                HoverHandler { id: less }
                                TapHandler { onTapped: root.expanded = Object.assign({}, root.expanded, { [group.modelData.app]: false }) }
                            }
                        }

                        // every card stays alive so a stack can unfold: cards under the top one grow out from behind it
                        Repeater {
                            model: group.modelData.items

                            Item {
                                id: item

                                required property var modelData
                                required property int index
                                readonly property real gap: index > 0 ? 8 * root.s : 0
                                // older notifications peek out under a collapsed stack
                                readonly property int peeks: index === 0 ? Math.min(group.modelData.items.length - 1, 2) : 0
                                property real unfolded: index === 0 || !group.stacked ? 1 : 0
                                property real peeking: group.stacked ? 1 : 0

                                Behavior on unfolded { NumberAnimation { duration: 500; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.spatial } }
                                Behavior on peeking { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.effects } }

                                Layout.fillWidth: true
                                implicitHeight: (gap + card.height) * unfolded + peeks * 8 * root.s * peeking
                                visible: unfolded > 0
                                opacity: Math.min(1, unfolded)
                                clip: true

                                Item {
                                    anchors { left: parent.left; right: parent.right; top: card.bottom }
                                    height: item.peeks * 8 * root.s * item.peeking
                                    clip: true

                                    Repeater {
                                        model: item.peeks

                                        Rectangle {
                                            required property int index
                                            x: (index + 1) * 10 * root.s
                                            y: (index + 1) * 8 * root.s - height
                                            width: parent.width - 2 * x
                                            height: 30 * root.s
                                            radius: Theme.radius + 4
                                            color: Theme.withAlpha(Theme.text, 0.09 - index * 0.03)
                                        }
                                    }
                                }

                                Rectangle {
                                    id: card

                                    y: item.gap
                                    width: parent.width
                                    height: entry.implicitHeight + 24 * root.s
                                    radius: Theme.radius + 4
                                    color: Theme.withAlpha(Theme.text, cardHover.hovered ? 0.11 : 0.07)

                                    HoverHandler { id: cardHover }
                                    TapHandler {
                                        onTapped: {
                                            if (group.stacked)
                                                root.expanded = Object.assign({}, root.expanded, { [group.modelData.app]: true });
                                            else {
                                                popover.close();
                                                Notifs.open(item.modelData);
                                            }
                                        }
                                    }

                                    HistoryEntry {
                                        id: entry
                                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 12 * root.s }
                                        s: root.s
                                        entry: item.modelData
                                    }

                                    Rectangle {
                                        visible: cardHover.hovered
                                        anchors { top: parent.top; right: parent.right; margins: 6 * root.s }
                                        width: 20 * root.s
                                        height: width
                                        radius: width / 2
                                        color: Theme.withAlpha(Theme.text, clearHover.hovered ? 0.2 : 0.12)

                                        HoverHandler { id: clearHover }
                                        // on a stack this clears the whole app
                                        TapHandler { onTapped: group.stacked ? Notifs.clear(group.modelData.app) : Notifs.remove(item.modelData) }

                                        Icon {
                                            anchors.centerIn: parent
                                            name: "x"
                                            size: Math.round(12 * root.s)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

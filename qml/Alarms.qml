// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import ClockApp.Core

Item {
    id: alarms
    property var adjustment: null
    property int tick: 0
    readonly property var list: { tick; return Clock.alarms }
    readonly property bool hasAny: list.some(b => b.turnedOn)
    readonly property var recurrence: [qsTr("Once"), qsTr("Workdays"), qsTr("Every day")]
    Timer { interval: 5000; repeat: true; running: alarms.visible; onTriggered: ++alarms.tick }
    // Without the sound library only the mute warning is missing
    Loader { id: sound; source: "qrc:/Design/components/Sound.qml" }

    function za(m) { return m < 60 ? qsTr("Rings in %1 min").arg(m) : m < 1440 ? qsTr("Rings in %1 h %2 min").arg(Math.floor(m / 60)).arg(m % 60) : qsTr("Rings in %1 d %2 h").arg(Math.floor(m / 1440)).arg(Math.floor(m / 60) % 24) }

    Flickable {
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: below.top; bottomMargin: Tokens.space3 }
        contentHeight: card.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        Group {
            id: card
            first: true; width: parent.width
            visible: alarms.list.length > 0
            Repeater {
                model: alarms.list.length
                delegate: SwitcherRow {
                    id: line
                    required property int index
                    readonly property var b: alarms.list[index] ?? ({ id: "", textLabel: "", recurrence: 0, turnedOn: false, za: -1, snoozed: false })
                    width: card.width; clickable: true
                    label: b.textLabel
                    description: alarms.recurrence[b.recurrence] + (b.za >= 0 ? ". " + (b.snoozed ? qsTr("Snoozed.") + " " : "") + alarms.za(b.za) : "")
                    is_on: b.turnedOn
                    onChange: yes => Clock.toggle(b.id, yes)
                    onTapped: alarms.adjustment.modify(b)
                }
            }
        }
    }
    Column {
        visible: alarms.list.length === 0
        anchors { centerIn: parent; verticalCenterOffset: -Tokens.space6 }
        spacing: Tokens.space2
        Character { anchors.horizontalCenter: parent.horizontalCenter; name: "clock"; extent: 32; tint: Tokens.text2 }
        TextLabel { anchors.horizontalCenter: parent.horizontalCenter; text: qsTr("No alarms yet") }
    }
    Column {
        id: below
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        spacing: Tokens.space3
        component Sentence: TextLabel { width: below.width; styleName: "male"; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter }
        Sentence { visible: Clock.cannotSave; color: Tokens.error; text: qsTr("The change couldn't be saved. The disk may be full.") }
        Sentence { visible: alarms.hasAny && sound.item !== null && (sound.item.isMuted || sound.item.loudness === 0); color: Tokens.warning; text: qsTr("Sound is off. You won't hear the alarm.") }
        Sentence { visible: alarms.hasAny; text: qsTr("The computer has to stay on and open to ring.") }
        TextButton { anchors.horizontalCenter: parent.horizontalCenter; main: true; character: "plus"; text: qsTr("Add alarm"); onTapped: alarms.adjustment.modify(null) }
    }
}

// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import ClockApp.Core

Item {
    id: countdown
    property int remaining: 0
    readonly property bool isSet: Clock.timerRunning || Clock.timerPaused
    readonly property int custom: /^\d{1,3}$/.test(pole.text.trim()) ? Number(pole.text) : 0
    function restore() { remaining = Math.max(0, Clock.remaining()) }
    Component.onCompleted: restore()
    Connections { target: Clock; function onChanged() { countdown.restore() } }
    Timer { interval: 200; repeat: true; running: countdown.visible && Clock.timerRunning; onTriggered: countdown.restore() }

    Column {
        visible: countdown.isSet
        anchors.centerIn: parent; spacing: Tokens.space5
        BigTime { anchors.horizontalCenter: parent.horizontalCenter; text: spellOut(countdown.remaining); opacity: Clock.timerPaused ? 0.6 : 1 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: Tokens.space2
            TextButton { main: true; character: Clock.timerPaused ? "play" : "paused"; text: Clock.timerPaused ? qsTr("Continue") : qsTr("Pause"); onTapped: Clock.timerPaused ? Clock.resumeTimer() : Clock.pauseTimer() }
            TextButton { text: qsTr("Cancel"); onTapped: Clock.cancelTimer() }
        }
        TextLabel { visible: Clock.timerRunning; anchors.horizontalCenter: parent.horizontalCenter; styleName: "male"; text: qsTr("It rings even when this window is closed.") }
    }
    Column {
        visible: !countdown.isSet
        anchors.centerIn: parent; spacing: Tokens.space5
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: Tokens.space2
            Repeater {
                model: [1, 5, 10, 15, 30]
                delegate: TextButton { required property int modelData; text: qsTr("%1 min").arg(modelData); onTapped: Clock.launchTimer(60 * modelData) }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: Tokens.space2
            Field { id: pole; width: 180; hint: qsTr("Minutes"); onConfirmed: if (countdown.custom) Clock.launchTimer(60 * countdown.custom) }
            TextButton { main: true; character: "play"; text: qsTr("Start"); enabled: countdown.custom > 0; opacity: enabled ? 1 : 0.45; onTapped: Clock.launchTimer(60 * countdown.custom) }
        }
    }
}

// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import ClockApp.Core

AppWindow {
    id: window
    title: qsTr("Clock")
    defaults: Qt.size(440, 580)
    minimumWidth: 380; minimumHeight: 460
    visible: true
    property string cast: Clock.timerRunning || Clock.timerPaused ? "countdown" : "alarms"
    Switching {
        id: parts
        anchors.horizontalCenter: parent.horizontalCenter; y: Tokens.space2
        options: [["alarms", qsTr("Alarms")], ["countdown", qsTr("Timer")], ["stopwatch", qsTr("Stopwatch")]]
        value: window.cast; onChosenCount: h => window.cast = h
    }
    Item {
        anchors { left: parent.left; right: parent.right; top: parts.bottom; bottom: parent.bottom; margins: Tokens.space4 }
        Alarms { anchors.fill: parent; visible: window.cast === "alarms"; adjustment: adjustment }
        Countdown { anchors.fill: parent; visible: window.cast === "countdown" }
        Stopwatch { anchors.fill: parent; visible: window.cast === "stopwatch" }
    }
    AlarmEdit { id: adjustment }
}

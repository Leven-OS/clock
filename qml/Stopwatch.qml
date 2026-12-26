// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import ClockApp.Core

Item {
    id: stopwatch
    property bool is_running: false
    property real drive: 0
    property real od: 0
    property real measured: 0
    function restore() { measured = drive + (is_running ? Clock.ticks() - od : 0) }
    function toggle() { if (is_running) { restore(); drive = measured; is_running = false } else { od = Clock.ticks(); is_running = true } }
    function reset() { is_running = false; drive = 0; restore() }
    Timer { interval: 50; repeat: true; running: stopwatch.is_running && stopwatch.visible; onTriggered: stopwatch.restore() }
    onVisibleChanged: if (visible) restore()
    Column {
        anchors.centerIn: parent; spacing: Tokens.space5
        BigTime { anchors.horizontalCenter: parent.horizontalCenter; text: spellOut(stopwatch.measured / 1000) + Qt.locale().decimalPoint + Math.floor(stopwatch.measured / 100) % 10 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: Tokens.space2
            TextButton { main: true; character: stopwatch.is_running ? "paused" : "play"; text: stopwatch.is_running ? qsTr("Stop") : qsTr("Start"); onTapped: stopwatch.toggle() }
            TextButton { text: qsTr("Reset"); enabled: stopwatch.measured > 0; opacity: enabled ? 1 : 0.45; onTapped: stopwatch.reset() }
        }
    }
}

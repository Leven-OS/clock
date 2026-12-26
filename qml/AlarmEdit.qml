// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import ClockApp.Core

Form {
    id: adjustment
    property string id_: ""
    property string recurrence: "0"
    readonly property int minutes: Clock.read(time.text)
    anchors.fill: parent
    breadth: 340
    headline: id_ ? qsTr("Edit alarm") : qsTr("New alarm")
    confirmButton: qsTr("Save")
    canConfirm: minutes >= 0
    function modify(b) {
        id_ = b ? b.id : ""
        time.text = b ? b.textLabel : ""
        recurrence = String(b ? b.recurrence : 0)
        open_up()
        time.takeFocus()
    }
    onConfirmed: Clock.save(id_, minutes, Number(recurrence))
    Column {
        x: Tokens.space5; width: parent.width - 2 * x
        spacing: Tokens.space3
        Field {
            id: time
            width: parent.width; hint: qsTr("Time, for example 7:30")
            error: text !== "" && adjustment.minutes < 0 && text.length > 3
            // Enter submits the form itself, the alarm would be saved twice here
            onCancelled: adjustment.closeUp()
        }
        Switching {
            options: [["0", qsTr("Once")], ["1", qsTr("Workdays")], ["2", qsTr("Every day")]]
            value: adjustment.recurrence; onChosenCount: h => adjustment.recurrence = h
        }
        TextButton { visible: adjustment.id_ !== ""; character: "eraseAfter"; text: qsTr("Delete alarm"); onTapped: { adjustment.closeUp(); Clock.erase(adjustment.id_) } }
    }
}

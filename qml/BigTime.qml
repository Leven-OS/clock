// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

Text {
    color: Tokens.text
    font { family: Tokens.strongFont; pixelSize: Tokens.fontDisplay; weight: Tokens.weightDisplay; features: ({ "tnum": 1 }) }
    textFormat: Text.PlainText
    horizontalAlignment: Text.AlignHCenter
    function spellOut(s) {
        const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60, twoDigits = n => String(n).padStart(2, "0")
        return (h ? h + ":" + twoDigits(m) : m) + ":" + twoDigits(Math.floor(s) % 60)
    }
}

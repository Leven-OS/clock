// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "launches.h"
#include "clock.h"

int main(int argc, char **argv)
{
    return runApp(argc, argv, "clock", "ClockApp", [](QApplication &app, QQmlApplicationEngine &) {
        qmlRegisterSingletonInstance("ClockApp.Core", 1, 0, "Clock", new Clock(&app));
    });
}

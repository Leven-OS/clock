# SPDX-FileCopyrightText: 2026 Project authors
# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.24)
project(clock VERSION 26.12.8 LANGUAGES C CXX)
if(PROJECT_IS_TOP_LEVEL)
    set(PLATFORM_CASTI "services")
    include(cmake/parts.cmake)
    parts(platform design)
    enable_testing()
endif()

# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# No Rust core: alarm math is in platform/services/, shared with the shell that rings
apps(clock ClockApp
    FILES src/main.cpp src/clock.cpp src/clock.h
    QML qml/Main.qml qml/Alarms.qml qml/AlarmEdit.qml qml/Countdown.qml qml/Stopwatch.qml qml/BigTime.qml
    LIBRARIES services)

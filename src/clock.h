// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "alarms.h"
#include <QElapsedTimer>
#include <QFileSystemWatcher>
#include <QObject>
#include <QVariantList>

// Alarm and timer settings; the shell rings, this only sets and shows
class Clock : public QObject
{
    Q_OBJECT
    // id, time (minutes), textLabel, recurrence, turnedOn, za (minutes left, -1 = never), snoozed
    Q_PROPERTY(QVariantList alarms READ alarms NOTIFY changed)
    Q_PROPERTY(bool timerRunning READ timerRunning NOTIFY changed)
    Q_PROPERTY(bool timerPaused READ timerPaused NOTIFY changed)
    Q_PROPERTY(bool cannotSave READ cannotSave NOTIFY changed)
public:
    explicit Clock(QObject *parent = nullptr);
    QVariantList alarms() const;
    bool timerRunning() const;
    bool timerPaused() const { return !m_z.countdown.is_running() && m_z.countdown.remaining > 0; }
    bool cannotSave() const { return m_error; }
    Q_INVOKABLE static int read(const QString &text);
    Q_INVOKABLE static QString textLabel(int minutes);
    Q_INVOKABLE void save(const QString &id, int time, int recurrence);
    Q_INVOKABLE void toggle(const QString &id, bool turnedOn);
    Q_INVOKABLE void erase(const QString &id);
    Q_INVOKABLE void launchTimer(int seconds);
    Q_INVOKABLE void pauseTimer();
    Q_INVOKABLE void resumeTimer();
    Q_INVOKABLE void cancelTimer();
    Q_INVOKABLE int remaining() const;
    // The stopwatch must not be affected by clock changes
    Q_INVOKABLE double ticks() const { return double(m_since.elapsed()); }
Q_SIGNALS:
    void changed();
private:
    void load();
    void write();
    Alarms::Assignment m_z;
    Alarms::Statuses m_s;
    QFileSystemWatcher m_watcher;
    QElapsedTimer m_since;
    bool m_error = false;
};

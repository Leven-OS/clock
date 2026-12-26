// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "clock.h"
#include <QDir>
#include <QFileInfo>
#include <QLocale>
#include <QRegularExpression>
#include <QUuid>

using namespace Qt::StringLiterals;
using Alarms::Alarm;

Clock::Clock(QObject *parent) : QObject(parent)
{
    m_since.start();
    const QString folder = QFileInfo(Alarms::requestPath()).absolutePath();
    QDir().mkpath(folder);
    m_watcher.addPath(folder);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, &Clock::load);
    load();
}

void Clock::load()
{
    m_z = Alarms::loadRequest(Alarms::requestPath());
    m_s = Alarms::loadStatuses(Alarms::statusPath());
    Q_EMIT changed();
}

void Clock::write()
{
    m_error = !Alarms::saveRequest(Alarms::requestPath(), m_z);
    Q_EMIT changed();
}

QVariantList Clock::alarms() const
{
    const QDateTime ted = QDateTime::currentDateTimeUtc();
    QVariantList v;
    for (const Alarm &b : m_z.alarms) {
        const auto s = m_s.value(b.id);
        const QDateTime when = Alarms::upcoming(b, s, ted);
        // A one-shot alarm that already rang is off, even if the spec does not say so yet
        v << QVariantMap{{u"id"_s, b.id}, {u"time"_s, b.time}, {u"textLabel"_s, textLabel(b.time)}, {u"recurrence"_s, int(b.recurrence)}, {u"turnedOn"_s, when.isValid() || s.ringing.isValid()},
                         {u"za"_s, when.isValid() ? qMax(0, int((ted.secsTo(when) + 59) / 60)) : -1}, {u"snoozed"_s, s.stashed.isValid()}};
    }
    return v;
}

int Clock::read(const QString &text)
{
    static const QRegularExpression tvar(u"^(\\d{1,2})(?:[:. ]?([0-5]\\d))?$"_s);
    const auto m = tvar.match(text.trimmed());
    if (!m.hasMatch() || m.capturedView(1).toInt() > 23)
        return -1;
    return m.capturedView(1).toInt() * 60 + m.capturedView(2).toInt();
}

QString Clock::textLabel(int minutes) { return QLocale().toString(QTime(minutes / 60, minutes % 60), QLocale::ShortFormat); }

void Clock::save(const QString &id, int time, int recurrence)
{
    if (time < 0 || time >= 1440)
        return;
    Alarm fresh{id.isEmpty() ? QUuid::createUuid().toString(QUuid::WithoutBraces) : id, time, Alarm::Recurrence(qBound(0, recurrence, 2)), true, QDateTime::currentDateTimeUtc()};
    const auto i = std::find_if(m_z.alarms.begin(), m_z.alarms.end(), [&](const Alarm &b) { return b.id == id; });
    if (i != m_z.alarms.end())
        *i = fresh;
    else
        m_z.alarms << fresh;
    std::stable_sort(m_z.alarms.begin(), m_z.alarms.end(), [](const Alarm &a, const Alarm &b) { return a.time < b.time; });
    write();
}

void Clock::toggle(const QString &id, bool turnedOn)
{
    for (Alarm &b : m_z.alarms)
        if (b.id == id) {
            b.turnedOn = turnedOn;
            if (turnedOn)
                b.assignedAt = QDateTime::currentDateTimeUtc();
        }
    write();
}

void Clock::erase(const QString &id)
{
    m_z.alarms.removeIf([&](const Alarm &b) { return b.id == id; });
    write();
}

bool Clock::timerRunning() const { return m_z.countdown.is_running() && !m_s.value(m_z.countdown.id()).dismissed.isValid() && remaining() > -Alarms::Countdown::MaxRinging; }

int Clock::remaining() const
{
    const auto &m = m_z.countdown;
    return m.is_running() ? int((QDateTime::currentDateTimeUtc().msecsTo(m.end) + 999) / 1000) : m.remaining;
}

void Clock::launchTimer(int seconds)
{
    if (seconds <= 0)
        return;
    m_z.countdown = {QDateTime::currentDateTimeUtc().addSecs(seconds), seconds, 0};
    write();
}

void Clock::pauseTimer()
{
    const int z = remaining();
    if (!timerRunning() || z <= 0)
        return;
    m_z.countdown = {{}, m_z.countdown.len, z};
    write();
}

void Clock::resumeTimer()
{
    if (!timerPaused())
        return;
    m_z.countdown = {QDateTime::currentDateTimeUtc().addSecs(m_z.countdown.remaining), m_z.countdown.len, 0};
    write();
}

void Clock::cancelTimer()
{
    m_z.countdown = {};
    write();
}

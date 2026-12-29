# Clock

Alarms, timer and stopwatch. Part of [Leven OS](https://github.com/Leven-OS).

![Clock](docs/screenshot.png)

## What it does
- One-time and repeating alarms with snooze
- Timer and stopwatch
- Alarms ring when the window is closed; the computer has to be on

## Layout
| Folder | Contents |
|---|---|
| `qml/` | alarms, timer, stopwatch |
| `src/` | application logic and talking to the alarm service |

Translations are in `translations/` folders; texts in code are English.

## Depends on
[design](https://github.com/Leven-OS/design) (elements and colours), [platform](https://github.com/Leven-OS/platform) (`services`).

## Install
Ubuntu 26.04. Download `leven-clock` from [Releases](https://github.com/Leven-OS/clock/releases) and `leven-design` from [design](https://github.com/Leven-OS/design/releases), then:

```bash
sudo apt install ./leven-design_*.deb ./leven-clock_*.deb
```

Flatpak: no: alarms are rung by Leven Desktop, which cannot see the data of a sandboxed app.

## Build and test
Ubuntu 26.04 with Qt 6 and KF6.

```bash
cmake -S . -B build -G Ninja && ninja -C build && ctest --test-dir build
```
The shared parts are downloaded from Leven-OS. To use local copies, add `-DPARTS=<folder with design and platform>`.
Click tests that need the whole system are in [leven](https://github.com/Leven-OS/leven).

## Before you change it
Look and behaviour: [9. Design language of the apps](https://github.com/Leven-OS/docs/blob/main/docs/specification/09-app-language.md). Shared elements belong to `design`, no private copies here.
Specification: [15. Clock](https://github.com/Leven-OS/docs/blob/main/docs/specification/15-clock.md).

Licence: GPL-3.0-or-later.

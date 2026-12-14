# Pomo

![Pomo popup](popup-preview.png)

A small, local Pomodoro timer for the Omarchy topbar. Click to open its card; right-click to start, pause or resume. The bar always shows today's completed sessions, with focused minutes when idle and a countdown while a timer is active.

- 25-minute focus, 5-minute short break, 15-minute long break after every fourth completed focus session.
- Breaks and the next focus session wait for you to start them.
- Completed sessions and settings survive shell reloads. Resetting a timer keeps your completed sessions.
- Focus audio: Rain (generated filtered noise), Brown noise, Ambient (a soft synthesized drone), or Off. Volume is adjustable. Audio stops during pauses and breaks. All sounds are generated locally; no network requests or accounts.
- The first eight dots fill as you finish sessions; additional sessions appear as a number beside them. Eight is a visual scale, not a limit.
- Atomic local storage under `$XDG_STATE_HOME/semir-pomo/state.json` (default `~/.local/state/semir-pomo/state.json`). Sessions use the local date of completion. Idle date updates at midnight. Retains up to 90 days of completion records.
- Running timers use a wall-clock deadline, including suspend. A restored timer overdue by more than five minutes is abandoned to avoid counting an overnight session.
- Follows Omarchy colors, fonts, motion, and mirrored popup layout. English, German and Danish catalogs; other languages fall back to English.

## Install

Requires the Omarchy Quickshell shell, Python 3 and mpv (already present on this machine).

```sh
python3 install.py
```

Installs `semir.pomo` in `~/.config/omarchy/plugins/`, replaces the previous `techywilbur.pomodoro` widget in its existing position, and backs up `shell.json`. The old plugin files and history are untouched. Omarchy hot-reloads the plugin. If needed, use `omarchy-shell shell reloadPlugins`.

```sh
omarchy-shell pomo status
omarchy-shell pomo toggle
omarchy-shell pomo reset
```

## Check

```sh
node tests/model.test.cjs
omarchy plugin validate .
omarchy agent look plugin .
bash tests/check-preview.sh
```

`tests/preview.qml` exercises the real service with isolated state and renders the actual popup. It needs a temporary Quickshell config root with the plugin copied to `Pomo/` and Omarchy's `Commons/` and `Ui/` modules linked beside `shell.qml`.

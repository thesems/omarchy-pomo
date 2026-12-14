# Pomo

![Pomo popup](popup-preview.png)

A small, local Pomodoro timer for the Omarchy topbar. Click to open its card; right-click to start, pause or resume. The bar shows a large timer icon and remaining time. Today's completed sessions and focused minutes are in the popup.

- 25-minute focus, 5-minute short break, 15-minute long break after every fourth completed focus session.
- Breaks start automatically when a focus session completes. The next focus session waits for you to start it.
- A fullscreen break countdown covers every monitor during breaks. Click anywhere or press Esc to dismiss it; the break continues in the topbar. Dismissal is preserved across shell restarts.
- Completed sessions and settings survive shell reloads. Resetting a timer keeps your completed sessions.
- Focus audio: Rain (Gentle, Steady, or Window recordings), Brown noise, Ambient (Chris Zabriskie’s full *Cylinder Eight* composition), Café (Jazz or Bossa nova mixed with coffee-shop ambience), or Off. Volume is adjustable. Audio stops during pauses and breaks and resumes at its previous position within the session. Playback uses local audio files; no streaming or accounts. See [soundtrack credits](sounds/CREDITS.md) for recording sources and licenses. Choose Rain, then Gentle (light rainfall), Steady (a ten-minute calm-rain recording), or Window (the original windy window recording). Rain has a three-second crossfade at each loop boundary; Ambient plays its full 5:39 duration; Café flavors mix real coffee-shop chatter with Jazz Brunch or Bossa Antigua by Kevin MacLeod. The recordings and mixes are normalized to -23 LUFS.
- The first eight dots fill as you finish sessions; additional sessions appear as a number beside them. Eight is a visual scale, not a limit.
- Atomic local storage under `$XDG_STATE_HOME/semir-pomo/state.json` (default `~/.local/state/semir-pomo/state.json`). Sessions use the local date of completion. Idle date updates at midnight. Retains up to 90 days of completion records.
- Running timers use a wall-clock deadline, including suspend. A restored timer overdue by more than five minutes is abandoned to avoid counting an overnight session.
- Follows Omarchy colors, fonts, motion, and mirrored popup layout. English, German and Danish catalogs; other languages fall back to English.

## Install

Requires the Omarchy Quickshell shell, Python 3 and mpv (already present on this machine).

```sh
git clone https://github.com/thesems/omarchy-pomo.git
cd omarchy-pomo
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

## License

Code is licensed under MIT. Third-party audio has separate licenses listed in [soundtrack credits](sounds/CREDITS.md).

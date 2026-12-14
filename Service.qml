import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs.Commons
import "Model.js" as Model

Item {
    id: root
    property var shell: null
    property var manifest: null
    property var timerState: Model.initial()
    property bool loaded: false
    property string error: ""
    property bool notificationsEnabled: true
    property bool overlayEnabled: true
    readonly property bool breakOverlayWanted: loaded && timerState.running && timerState.phase !== "focus" && !timerState.breakDismissed
    readonly property bool overlayVisible: overlayEnabled && breakOverlayWanted
    function dismissBreak() { update({breakDismissed: true}); save() }
    property bool changingAudio: false
    property string lastMusic: "off"
    property real audioElapsedMs: 0
    property real audioStartedAt: 0
    property string day: Model.dayKey(Date.now())
    readonly property string directory: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/semir-pomo"
    readonly property string source: manifest && manifest.__sourceDir ? String(manifest.__sourceDir).replace(/^file:\/\//, "").replace(/\/$/, "") : ""
    readonly property var totals: Model.stats(timerState.sessions, day)
    readonly property string clock: Model.clock(timerState.remaining)
    readonly property bool playing: loaded && timerState.running && timerState.phase === "focus" && timerState.music !== "off"
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

    function update(values) {
        var next = Object.assign({}, timerState, values)
        timerState = next
    }
    function save() {
        if (loaded) storage.setText(JSON.stringify(timerState) + "\n")
    }
    function toggle() {
        if (!loaded) return
        if (timerState.running) {
            tick()
            if (timerState.running) update({running: false, remaining: Math.max(0, timerState.endsAt - Date.now()), endsAt: 0})
        } else update({running: true, started: true, endsAt: Date.now() + timerState.remaining})
        save()
    }
    function reset() {
        if (!loaded) return
        update({running: false, started: false, endsAt: 0, remaining: Model.duration(timerState.phase), breakDismissed: false})
        save()
    }
    function selectPhase(phase) {
        if (!loaded || ['focus', 'short', 'long'].indexOf(phase) < 0 || timerState.started) return
        update({phase: phase, remaining: Model.duration(phase)})
        save()
    }
    function selectMusic(music) {
        if (!loaded || !Model.validMusic(music)) return
        update({music: music}); save()
    }
    function setVolume(value) {
        update({volume: Math.max(0, Math.min(100, Math.round(value)))}); save()
    }
    function tick() {
        if (!timerState.running) return
        var left = timerState.endsAt - Date.now()
        if (left > 0) { update({remaining: left}); return }
        var focused = timerState.phase === "focus"
        timerState = Model.finish(timerState, timerState.endsAt)
        day = Model.dayKey(Date.now())
        save()
        if (notificationsEnabled) Quickshell.execDetached(["omarchy-notification-send", "Pomo", strings.t(focused ? "focusDone" : "breakDone")])
    }
    function restartAudio() {
        if (audioStartedAt > 0) audioElapsedMs += Date.now() - audioStartedAt
        audioStartedAt = 0
        if (lastMusic !== timerState.music) audioElapsedMs = 0
        lastMusic = timerState.music
        changingAudio = true
        audio.running = false
        audioRestart.restart()
    }
    readonly property string audioKey: playing ? timerState.music + ":" + timerState.volume : ""
    onAudioKeyChanged: restartAudio()
    Timer {
        id: audioRestart
        interval: 100
        onTriggered: {
            if (!root.playing) return
            if (!root.source) { root.error = strings.t("audioError"); return }
            var soundtrack = Model.SOUNDTRACKS[root.timerState.music]
            var file = soundtrack.file
            var length = soundtrack.seconds
            var offset = (root.audioElapsedMs / 1000) % length
            audio.command = ["mpv", "--no-config", "--no-video", "--no-terminal", "--loop-file=inf", "--audio-display=no", "--script=" + root.source + "/sounds/resume.lua", "--script-opts=pomo-start=" + offset.toFixed(3), "--volume=" + root.timerState.volume, root.source + "/sounds/" + file]
            root.audioStartedAt = Date.now()
            root.changingAudio = false
            root.error = ""
            audio.running = true
        }
    }
    Process {
        id: audio
        onExited: function(code, status) { if (code !== 0 && root.playing && !root.changingAudio) root.error = strings.t("audioError") }
    }
    // Only the active countdown ticks. The daily date changes once at midnight.
    Timer { interval: 250; repeat: true; running: root.loaded && root.timerState.running; onTriggered: root.tick() }
    function scheduleMidnight() {
        var next = new Date(); next.setHours(24, 0, 0, 20)
        midnight.interval = Math.max(1, next.getTime() - Date.now())
        midnight.restart()
    }
    onLoadedChanged: if (loaded) scheduleMidnight()
    Timer {
        id: midnight
        onTriggered: { root.day = Model.dayKey(Date.now()); root.scheduleMidnight() }
    }
    FileView {
        id: storage
        path: root.directory + "/state.json"
        preload: false
        watchChanges: false
        atomicWrites: true
        printErrors: false
        onSaveFailed: root.error = strings.t("saveError")
    }
    Process {
        id: loader
        command: ["python3", root.source + "/state-read", root.directory]
        stdout: StdioCollector {
            onStreamFinished: {
                root.timerState = Model.restore(text, Date.now())
                root.loaded = true
                root.tick()
            }
        }
        onExited: function(code, status) {
            if (code !== 0) { root.error = strings.t("loadError"); root.loaded = true }
        }
    }
    Component.onCompleted: Qt.callLater(function() { loader.running = true })
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            visible: root.overlayVisible
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "semir-pomo-break"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            BreakContent {
                anchors.fill: parent
                service: root
                onDismissed: root.dismissBreak()
            }
        }
    }
    IpcHandler {
        target: "pomo"
        function status(): string { return JSON.stringify({loaded: root.loaded, phase: root.timerState.phase, running: root.timerState.running, remaining: root.clock, today: root.totals, music: root.timerState.music, error: root.error}) }
        function toggle(): void { root.toggle() }
        function reset(): void { root.reset() }
    }
}

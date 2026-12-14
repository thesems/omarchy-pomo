import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "Pomo" as Pomo

ShellRoot {
    id: harness
    property int step: 0
    QtObject {
        id: fakeBar
        property bool vertical: false
        property bool foregroundAnimationEnabled: false
        property int barSize: 26
        property string position: "top"
        property string fontFamily: Style.font.family
        property color barForeground: Commons.Color.foreground
        property color foreground: Commons.Color.foreground
        property color urgent: Commons.Color.urgent
        property var activePopout: null
        function requestPopout(owner) { activePopout = owner }
        function releasePopout(owner) { activePopout = null }
    }
    Pomo.Service {
        id: engine
        manifest: ({__sourceDir: Quickshell.env("POMO_PROJECT_DIR")})
        notificationsEnabled: false
        overlayEnabled: false
    }
    FloatingWindow {
        implicitWidth: 450
        implicitHeight: 55
        color: Commons.Color.background
        Pomo.BarWidget { id: widget; anchors.centerIn: parent; height: 26; bar: fakeBar; previewService: engine }
    }
    QtObject {
        id: breakSample
        property var timerState: ({phase: "short", remaining: 243000})
        property string clock: "04:03"
    }
    FloatingWindow {
        implicitWidth: 960
        implicitHeight: 600
        color: Commons.Color.background
        Pomo.BreakContent {
            id: breakPreview
            anchors.fill: parent
            service: breakSample
        }
    }
    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: {
            if (!engine.loaded) return
            if (harness.step === 0) {
                engine.toggle()
                if (!engine.timerState.running) throw new Error("Start failed")
            } else if (harness.step === 1) {
                engine.toggle()
                if (engine.timerState.running || engine.timerState.remaining >= 1500000) throw new Error("Pause failed")
                engine.reset()
                engine.selectPhase("short")
                if (engine.timerState.remaining !== 300000) throw new Error("Break selection failed")
                engine.selectPhase("focus")
                engine.update({started: true, running: true, endsAt: Date.now() - 10})
                engine.tick()
                if (engine.totals.count !== 1 || engine.timerState.phase !== "short" || !engine.timerState.running) throw new Error("Completion failed")
                if (!engine.breakOverlayWanted) throw new Error("Break overlay was not requested")
                engine.dismissBreak()
                if (engine.breakOverlayWanted || !engine.timerState.running) throw new Error("Dismissal changed the timer")
                engine.update({endsAt: Date.now() - 10})
                engine.tick()
                if (engine.timerState.phase !== "focus" || engine.timerState.running || engine.timerState.started) throw new Error("Next focus started automatically")
                engine.reset()
                engine.selectPhase("focus")
                engine.update({sessions: [{at: Date.now()-60000, minutes: 25}, {at: Date.now()-120000, minutes: 25}, {at: Date.now()-180000, minutes: 25}], started: true, remaining: 1122000, music: 'cafe-jazz'})
                widget.popupSurface.triggerMode = "hover"
                widget.open()
            } else if (harness.step === 3) {
                var card = widget.popupSurface.contentItem[0].parent.parent
                card.grabToImage(function(result) {
                    result.saveToFile(Quickshell.env("POMO_PROJECT_DIR") + "/popup-preview.png")
                    breakPreview.grabToImage(function(image) {
                        image.saveToFile(Quickshell.env("POMO_PROJECT_DIR") + "/break-preview.png")
                        console.log("POMO_RUNTIME_OK")
                        Qt.quit()
                    })
                })
            }
            harness.step++
        }
    }
    Timer { interval: 10000; running: true; onTriggered: { console.log("POMO_TEST_TIMEOUT"); Qt.quit() } }
}

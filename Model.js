.pragma library

var SOUNDTRACKS = {
    "rain": {file: "rain.ogg", seconds: 78.658776},
    "rain-light": {file: "rain-light.ogg", seconds: 57.3},
    "rain-calm": {file: "rain-calm.ogg", seconds: 597.1},
    "brown": {file: "brown.wav", seconds: 30},
    "ambient": {file: "ambient.ogg", seconds: 338.88},
    "cafe-jazz": {file: "cafe-jazz.ogg", seconds: 320.1},
    "cafe-bossa": {file: "cafe-bossa.ogg", seconds: 280.3}
}
function validMusic(value) { return value === "off" || Object.prototype.hasOwnProperty.call(SOUNDTRACKS, value) }
function isCafe(value) { return value === "cafe-jazz" || value === "cafe-bossa" }
function isRain(value) { return value === "rain" || value === "rain-light" || value === "rain-calm" }

function dayKey(time) {
    var date = new Date(time)
    return date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0') + '-' + String(date.getDate()).padStart(2, '0')
}
function clock(ms) {
    var seconds = Math.max(0, Math.ceil(ms / 1000))
    return String(Math.floor(seconds / 60)).padStart(2, '0') + ':' + String(seconds % 60).padStart(2, '0')
}
function duration(phase) { return (phase === 'focus' ? 25 : phase === 'long' ? 15 : 5) * 60000 }
function initial() {
    return {phase: 'focus', running: false, started: false, remaining: duration('focus'), endsAt: 0,
            sessions: [], cycle: 0, music: 'off', volume: 35, breakDismissed: false}
}
function restore(raw, now) {
    var next = initial()
    try {
        var saved = JSON.parse(raw)
        if (!saved || typeof saved !== 'object') return next
        if (['focus', 'short', 'long'].indexOf(saved.phase) >= 0) next.phase = saved.phase
        next.remaining = Number.isFinite(saved.remaining) ? Math.min(duration(next.phase), Math.max(0, saved.remaining)) : duration(next.phase)
        next.breakDismissed = saved.breakDismissed === true
        next.started = saved.started === true
        next.running = next.started && saved.running === true && Number.isFinite(saved.endsAt) && saved.endsAt > 0 && saved.endsAt <= now + duration(next.phase)
        next.endsAt = next.running ? saved.endsAt : 0
        next.cycle = Number.isInteger(saved.cycle) ? Math.max(0, Math.min(3, saved.cycle)) : 0
        if (validMusic(saved.music)) next.music = saved.music
        if (Number.isFinite(saved.volume)) next.volume = Math.max(0, Math.min(100, Math.round(saved.volume)))
        if (Array.isArray(saved.sessions)) next.sessions = saved.sessions.filter(function(s) {
            return s && Number.isFinite(s.at) && s.at > now - 90 * 86400000 && s.at <= now && s.minutes === 25
        }).slice(-5000)
        // A session missed by more than five minutes is abandoned, rather than counted as work overnight.
        if (next.running && next.endsAt < now - 300000) {
            next.running = false; next.started = false; next.remaining = duration(next.phase); next.endsAt = 0
        }
    } catch (error) {}
    return next
}
function stats(sessions, day) {
    var count = 0, minutes = 0
    for (var i = 0; i < sessions.length; i++) {
        if (dayKey(sessions[i].at) === day) { count++; minutes += sessions[i].minutes }
    }
    return {count: count, minutes: minutes}
}
function finish(current, at) {
    var next = JSON.parse(JSON.stringify(current))
    var completedFocus = next.phase === 'focus'
    if (completedFocus) {
        next.sessions.push({at: at, minutes: 25})
        next.cycle = (next.cycle + 1) % 4
        next.phase = next.cycle === 0 ? 'long' : 'short'
    } else next.phase = 'focus'
    next.breakDismissed = false
    next.remaining = duration(next.phase)
    next.running = completedFocus
    next.started = completedFocus
    next.endsAt = completedFocus ? at + next.remaining : 0
    return next
}

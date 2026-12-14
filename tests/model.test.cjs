const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const model = {};
vm.createContext(model);
vm.runInContext(fs.readFileSync(__dirname + '/../Model.js', 'utf8').replace('.pragma library', ''), model);
const now = new Date(2026, 11, 14, 14).getTime();
const s = model.initial();
assert.equal(model.clock(25001), '00:26');
assert.equal(model.clock(-10), '00:00');
assert.equal(model.restore('broken', now).remaining, 1500000);
let next = s;
for (let i=0; i<4; i++) {
  next = model.finish(next, now+i);
  assert.equal(next.phase, i === 3 ? 'long' : 'short');
  assert.equal(next.running, true);
  assert.equal(next.started, true);
  assert.equal(next.endsAt, now+i+model.duration(next.phase));
  next = model.finish(next, now+i);
  assert.equal(next.running, false);
  assert.equal(next.started, false);
  assert.equal(next.endsAt, 0);
}
assert.equal(next.phase, 'focus');
assert.equal(next.sessions.length, 4);
assert.equal(model.stats(next.sessions, model.dayKey(now)).minutes, 100);
assert.equal(model.stats(next.sessions, model.dayKey(now+86400000)).count, 0);
const overdue = {...s, running: true, started: true, endsAt: now-600000};
assert.equal(model.restore(JSON.stringify(overdue), now).running, false);
const recent = {...s, running: true, started: true, endsAt: now-1000};
assert.equal(model.restore(JSON.stringify(recent), now).running, true);
assert.equal(model.finish(model.restore(JSON.stringify(recent), now), now-1000).sessions.length, 1);
assert.equal(model.restore(JSON.stringify({...s, volume: 999, music: '<img src=x>'}), now).volume, 100);
assert.equal(model.restore(JSON.stringify({...s, music: '<img src=x>'}), now).music, 'off');
assert.equal(model.restore(JSON.stringify({...s, sessions: [{at: now, minutes: -25}]}), now).sessions.length, 0);
for (const lang of ['da', 'de']) {
  assert.deepEqual(Object.keys(JSON.parse(fs.readFileSync(__dirname+'/../i18n/'+lang+'.json'))).sort(), Object.keys(JSON.parse(fs.readFileSync(__dirname+'/../i18n/en.json'))).sort());
}
for (const music of ['rain', 'rain-light', 'rain-calm', 'brown', 'ambient', 'cafe-jazz', 'cafe-bossa']) {
  assert.equal(model.restore(JSON.stringify({...s, music}), now).music, music);
  assert.ok(fs.existsSync(__dirname + '/../sounds/' + model.SOUNDTRACKS[music].file));
}
assert.equal(model.validMusic('__proto__'), false);
assert.equal(model.isRain('rain-light'), true);
assert.equal(model.isRain('ambient'), false);
assert.equal(model.isCafe('cafe-jazz'), true);
assert.equal(model.isCafe('cafe-bossa'), true);
assert.equal(model.isCafe('ambient'), false);
assert.equal(model.restore(JSON.stringify({...s, breakDismissed: true}), now).breakDismissed, true);
assert.equal(model.finish({...s, breakDismissed: true}, now).breakDismissed, false);
console.log('Timer transitions, long breaks, daily totals, restart recovery, validation and catalogs passed.');

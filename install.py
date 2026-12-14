#!/usr/bin/env python3
"""Install the user-owned plugin and replace its predecessor in place."""
from pathlib import Path
import datetime
import json
import os
import shutil
import tempfile
import subprocess

source = Path(__file__).resolve().parent
config = Path.home() / '.config/omarchy'
target = config / 'plugins/semir.pomo'
target.mkdir(parents=True, exist_ok=True)
for name in ['BreakContent.qml', 'BarWidget.qml', 'Service.qml', 'PlainText.qml', 'Model.js', 'manifest.json', 'state-read']:
    shutil.copy2(source / name, target / name)
for name in ['i18n', 'sounds']:
    shutil.copytree(source / name, target / name, dirs_exist_ok=True)
# Carry over today's standard 25-minute sessions once, without changing old history.
state = Path(os.environ.get('XDG_STATE_HOME', Path.home() / '.local/state')) / 'semir-pomo/state.json'
old_reader = config / 'plugins/techywilbur.pomodoro/pomo-state-read'
if not state.exists() and old_reader.is_file():
    previous = subprocess.run(['python3', str(old_reader)], capture_output=True, text=True, timeout=5)
    try:
        old = json.loads(previous.stdout)
        count = old.get('todayCount', 0)
        today = datetime.date.today().isoformat()
        if old.get('day') == today and type(count) is int and 0 < count <= 100 and old.get('todayMinutes') == count * 25:
            state.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
            timestamp = int(datetime.datetime.now().timestamp() * 1000)
            state.write_text(json.dumps({'sessions': [{'at': timestamp, 'minutes': 25} for _ in range(count)]}) + '\n')
            print('Carried over ' + str(count) + ' completed sessions from today.')
    except (ValueError, TypeError):
        pass
settings = config / 'shell.json'
raw = settings.read_text()
value = json.loads(raw)
layout = value.setdefault('bar', {}).setdefault('layout', {})
placed = False
for section, entries in layout.items():
    replacement = []
    for entry in entries:
        if entry.get('id') in ['techywilbur.pomodoro', 'semir.pomo']:
            if not placed:
                replacement.append({'id': 'semir.pomo'})
                placed = True
        else:
            replacement.append(entry)
    layout[section] = replacement
if not placed:
    layout.setdefault('centerEnd', []).append({'id': 'semir.pomo'})
# A keep-loaded service can also be explicitly enabled independently of its bar widget.
if isinstance(value.get('plugins'), list):
    value['plugins'] = [entry for entry in value['plugins'] if entry.get('id') != 'techywilbur.pomodoro']
backup = settings.with_name('shell.json.pomo-backup-' + datetime.datetime.now().strftime('%Y%m%d-%H%M%S'))
shutil.copy2(settings, backup)
fd, temporary = tempfile.mkstemp(dir=config, prefix='.pomo-shell-')
try:
    with os.fdopen(fd, 'w') as stream:
        json.dump(value, stream, indent=2)
        stream.write('\n')
    os.chmod(temporary, settings.stat().st_mode & 0o777)
    os.replace(temporary, settings)
finally:
    if os.path.exists(temporary):
        os.unlink(temporary)
print('Installed Pomo. Previous bar configuration: ' + str(backup))

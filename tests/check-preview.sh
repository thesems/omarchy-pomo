#!/bin/bash
set -euo pipefail
project=$(cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d /tmp/pomo-preview-XXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir "$work/Pomo" "$work/state"
cp "$project/"*.qml "$project/Model.js" "$work/Pomo/"
cp -r "$project/i18n" "$work/Pomo/"
ln -s /usr/share/omarchy/shell/Commons "$work/Commons"
ln -s /usr/share/omarchy/shell/Ui "$work/Ui"
cp "$project/tests/preview.qml" "$work/shell.qml"
POMO_PROJECT_DIR="$project" XDG_STATE_HOME="$work/state" timeout 15 quickshell -p "$work" --no-color 2>&1 | tee "$work/log"
rg -q 'POMO_RUNTIME_OK' "$work/log"
if rg 'ERROR|WARN scene|POMO_TEST_TIMEOUT' "$work/log"; then exit 1; fi

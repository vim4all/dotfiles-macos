#!/bin/bash
# CI only (GitHub macOS runner): start AeroSpace with this config, open a few
# windows, press some Alt keys and check what AeroSpace reports.
#   tests/ci-smoke.sh <screenshot dir>
set -uo pipefail
SHOTS="${1:-/tmp/shots}"
mkdir -p "$SHOTS"
fails=0
check() { # name, command…
  local name=$1; shift
  if "$@"; then echo "ok   $name"; else echo "FAIL $name"; fails=$((fails + 1)); fi
}
shot() { screencapture -x "$SHOTS/$1.png" 2>/dev/null || true; }
key() { # key code, modifiers (AppleScript list)
  osascript -e "tell application \"System Events\" to key code $1 using {$2}"
  sleep 1
}
focused_ws() { aerospace list-workspaces --focused; }
count() { aerospace list-windows --workspace "$1" 2>/dev/null | grep -c .; }

# AeroSpace needs the Accessibility permission. The runner's image allows
# writing the system TCC database (it grants its own tools the same way).
app=/Applications/AeroSpace.app
db="/Library/Application Support/com.apple.TCC/TCC.db"
for client in bobko.aerospace /usr/bin/osascript; do
  type=0; [ "${client#/}" != "$client" ] && type=1
  sudo sqlite3 "$db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) VALUES ('kTCCServiceAccessibility', '$client', $type, 2, 4, 1, 'UNUSED', 0);" \
    || echo "could not grant Accessibility to $client"
done

aerospace --version || true

open "$app"
for _ in $(seq 30); do aerospace list-workspaces --focused >/dev/null 2>&1 && break; sleep 1; done
check "AeroSpace server answers" aerospace list-workspaces --focused
check "config has no errors (reload-config --dry-run)" aerospace reload-config --dry-run --no-gui
shot 01-started

# A few windows to tile
open -na TextEdit; sleep 2
osascript -e 'tell application "TextEdit" to make new document' >/dev/null
osascript -e 'tell application "TextEdit" to make new document' >/dev/null
open -a Calculator
sleep 3
aerospace list-windows --all
shot 02-windows

# Keys go through System Events, the same path as a real key press
key 18 "option down"                       # Alt+1
check "Alt+1 → workspace 1" test "$(focused_ws)" = 1
key 19 "option down"                       # Alt+2
check "Alt+2 → workspace 2" test "$(focused_ws)" = 2
key 18 "option down"                       # back to 1
key 13 "option down"                       # Alt+W: accordion (i3 tabbed)
shot 03-accordion
key 14 "option down"                       # Alt+E: back to tiles
shot 04-tiles

# Alt+Shift+- hides the focused window in the scratchpad, Alt+- brings it back
before=$(count 1)
key 27 "option down, shift down"
check "Alt+Shift+- → window in scratchpad S" test "$(count S)" -ge 1
key 27 "option down"
check "Alt+- → window back on workspace 1" test "$(count 1)" = "$before"
shot 05-scratchpad-back

# Alt+Shift+3: move the window to workspace 3, focus stays on 1
key 20 "option down, shift down"
check "Alt+Shift+3 → a window on workspace 3" test "$(count 3)" -ge 1
check "focus stayed on workspace 1" test "$(focused_ws)" = 1

# Alt+/: the key list opens in a floating kitty window
key 44 "option down"
sleep 3
check "Alt+/ → 'AeroSpace keys' window" sh -c "aerospace list-windows --all --format '%{window-title}' | grep -q '^AeroSpace keys$'"
shot 06-keys
osascript -e 'tell application "kitty" to quit' 2>/dev/null || true

# Alt+Shift+E then Esc: the exit mode cancels and AeroSpace keeps running
key 14 "option down, shift down"
key 53 ""
check "Alt+Shift+E, Esc → still running" aerospace list-workspaces --focused

echo "$fails check(s) failed"
exit "$fails"

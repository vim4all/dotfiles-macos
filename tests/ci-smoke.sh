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

# AeroSpace needs the Accessibility permission
"$(dirname "$0")/grant-accessibility.sh"
# The menu bar auto-hides (tweaks.sh), so SketchyBar takes its place; tweaks.sh
# ran before the permission above, so do it again now
osascript -e 'tell application "System Events" to tell dock preferences to set autohide menu bar to true' || true
app=/Applications/AeroSpace.app

aerospace --version || true

open "$app"
for _ in $(seq 30); do aerospace list-workspaces --focused >/dev/null 2>&1 && break; sleep 1; done
check "AeroSpace server answers" aerospace list-workspaces --focused
check "config has no errors (reload-config --dry-run)" aerospace reload-config --dry-run --no-gui
shot 01-started

# A few windows to tile
open -na TextEdit
open -a Calculator
sleep 3
aerospace list-windows --all
shot 02-windows

# SketchyBar (started by AeroSpace): running, with the focused workspace shown
bar_item_shows() { grep -q '"drawing": "on"' <<< "$(sketchybar --query "$1" 2>/dev/null)"; }
for _ in $(seq 10); do pgrep -x sketchybar >/dev/null && break; sleep 1; done
sleep 3
check "SketchyBar is running" pgrep -x sketchybar
check "bar shows workspace $(focused_ws)" bar_item_shows "space.$(focused_ws)"
check "bar shows the clock" bar_item_shows clock
shot 02b-bar

# Keys go through System Events, the same path as a real key press
key 18 "option down"                       # Alt+1
check "Alt+1 → workspace 1" test "$(focused_ws)" = 1
key 19 "option down"                       # Alt+2
check "Alt+2 → workspace 2" test "$(focused_ws)" = 2
check "bar shows workspace 2" bar_item_shows space.2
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
# like i3's scratchpad show: pressed again, the window goes back to the scratchpad
key 27 "option down"
check "Alt+- again → window back in scratchpad S" test "$(count S)" -ge 1
key 27 "option down"

# Alt+Shift+Space floats the focused window; Alt+Space moves focus to the
# tiled ones and back (i3's focus mode_toggle)
layout() { aerospace list-windows --focused --format '%{window-layout}'; }
aerospace layout tiling     # the window Alt+- brought back floats: start from a tiled one
key 49 "option down, shift down"
key 49 "option down"
check "Alt+Space → focus on a tiled window" test "$(layout)" != floating
key 49 "option down"
check "Alt+Space again → focus on the floating one" test "$(layout)" = floating
key 49 "option down, shift down"
shot 05-scratchpad-back

# Alt+Shift+3: move the window to workspace 3, focus stays on 1
key 20 "option down, shift down"
check "Alt+Shift+3 → a window on workspace 3" test "$(count 3)" -ge 1
check "focus stayed on workspace 1" test "$(focused_ws)" = 1

# Alt+/: keys.sh starts kitty with the key list. kitty can't open a window on
# the runner (its virtual Mac has no OpenGL 3.3), so check that kitty was
# started for it, and check the list itself with fzf in filter mode.
key 44 "option down"
kitty_started() { pgrep -f 'kitty --title AeroSpace keys' >/dev/null; }
for _ in $(seq 10); do kitty_started && break; sleep 1; done
check "Alt+/ → kitty started for the key list" kitty_started
list=$(FZF_DEFAULT_OPTS='--filter=' ~/.config/aerospace/scripts/keys.sh --list)
list_ok() { grep -q 'Alt+Enter.*kitty' <<< "$list" && grep -q 'Alt+O .*Obsidian overlay' <<< "$list" && grep -q 'resize: H' <<< "$list"; }
check "key list has Alt+Enter, Alt+O and resize keys" list_ok
echo "$list" | head -5
pkill -f 'kitty --title AeroSpace keys' 2>/dev/null || true

# Alt+N: quick capture opens fzf in a floating kitty. As for Alt+/, kitty
# can't open a window here: check that it was started for it, then run the
# prompt itself in tmux (a real terminal), type a line and press Enter.
inbox=~/Documents/RemoteKnowledgeBase/99_Input/Inbox.md
note="ci capture $RANDOM"
key 45 "option down"
qc_started() { pgrep -f 'kitty --title Quick capture' >/dev/null; }
for _ in $(seq 10); do qc_started && break; sleep 1; done
check "Alt+N → kitty started for quick capture" qc_started
pkill -f 'kitty --title Quick capture' 2>/dev/null || true
tmux new -d -s qc -x 90 -y 14 ~/.config/aerospace/scripts/quick-capture.sh --tty
sleep 2
tmux send-keys -t qc "$note" Enter
captured() { grep -q -- "$note" "$inbox" 2>/dev/null; }
for _ in $(seq 10); do captured && break; sleep 1; done
check "quick capture: Enter adds the line to the Obsidian inbox" captured
tmux new -d -s qc2 -x 90 -y 14 ~/.config/aerospace/scripts/quick-capture.sh --tty
sleep 2
tmux send-keys -t qc2 "not this" Escape
sleep 2
check "quick capture: Esc adds nothing" test "$(grep -c 'not this' "$inbox")" = 0
tmux kill-session -t qc 2>/dev/null; tmux kill-session -t qc2 2>/dev/null || true
shot 07-quick-capture

# Alt+Shift+E then Esc: the exit mode cancels and AeroSpace keeps running.
# SketchyBar shows the mode in the meantime.
key 14 "option down, shift down"
check "SketchyBar shows the exit mode" bar_item_shows mode
shot 08-bar-exit-mode
key 53 ""
check "Alt+Shift+E, Esc → still running" aerospace list-workspaces --focused

echo "$fails check(s) failed"
exit "$fails"

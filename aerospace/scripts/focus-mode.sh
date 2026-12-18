#!/bin/bash
# Alt+Shift+F (i3: focus-mode.py): focus mode, one key for "heads down".
#   on:  the window goes fullscreen, Do Not Disturb, a Pomodoro starts
#        (pom.py, unless one is already running)
#   off: all undone
# It also ends by itself when the Pomodoro's work phase is over, so the break
# reaches you (SketchyBar's desk.py does that), or after 3 hours.
#
# Do Not Disturb: macOS has no command for it, but Shortcuts can do it. Make
# two shortcuts in the Shortcuts app, each with one "Set Focus" action:
#   "Focus mode on"   Set Do Not Disturb On (Until Turned Off)
#   "Focus mode off"  Set Do Not Disturb Off
# Without them focus mode still does fullscreen + Pomodoro.
#
#   focus-mode.sh [toggle | on | off [REASON] | status]
set -u
STATE="$HOME/.cache/focus-mode.json"
POM="$HOME/.config/tmux_workspaces/pom.py"

notify() { osascript -e 'on run argv' -e 'display notification (item 2 of argv) with title (item 1 of argv)' -e 'end run' "$1" "$2" 2>/dev/null; }
shortcut() { shortcuts list 2>/dev/null | grep -qx "$1" && shortcuts run "$1" 2>/dev/null; }
bar() { sketchybar --trigger desk_update 2>/dev/null; }

on() {
  [ -e "$STATE" ] && return 0
  local id
  id=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)
  [ -n "$id" ] && aerospace fullscreen --window-id "$id" on 2>/dev/null
  mkdir -p "$(dirname "$STATE")"
  printf '{"since": %s, "id": "%s", "seen_work": false}\n' "$(date +%s)" "$id" > "$STATE"
  if shortcuts list 2>/dev/null | grep -qx 'Focus mode on'; then
    notify "Focus mode on" "Notifications wait until the break"
    sleep 1
    shortcut 'Focus mode on'
  else
    notify "Focus mode on" "No Do Not Disturb: make the 'Focus mode on' / 'off' shortcuts (see focus-mode.sh)"
  fi
  [ -f "$POM" ] && (python3 "$POM" start >/dev/null 2>&1 &)
  bar
}

off() {
  [ -e "$STATE" ] || return 0
  local since id mins
  since=$(sed -n 's/.*"since": *\([0-9]*\).*/\1/p' "$STATE")
  id=$(sed -n 's/.*"id": *"\([0-9]*\)".*/\1/p' "$STATE")
  rm -f "$STATE"
  shortcut 'Focus mode off'
  [ -n "$id" ] && aerospace fullscreen --window-id "$id" off 2>/dev/null
  mins=$(( ($(date +%s) - ${since:-$(date +%s)}) / 60 ))
  notify "Focus mode off" "${1:+$1 · }$mins min focused"
  bar
}

case "${1:-toggle}" in
  toggle) if [ -e "$STATE" ]; then off; else on; fi ;;
  on) on ;;
  off) off "${2:-}" ;;
  status) if [ -e "$STATE" ]; then echo on; else echo off; fi ;;
  *) sed -n '2,16p' "$0"; exit 1 ;;
esac

#!/bin/bash
# Like i3: show workspaces that have windows, plus the focused one.
# Focused: mauve. Shown on another monitor: surface1. Others: dim.
source "$CONFIG_DIR/env.sh"
focused=${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused)}
busy=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "
visible=" $(aerospace list-workspaces --monitor all --visible | tr '\n' ' ') "
args=()
for sid in 1 2 3 4 5 6 7 8 9 10; do
  if [ "$sid" = "$focused" ]; then
    args+=(--set "space.$sid" drawing=on background.color="$MAUVE" background.border_color="$MAUVE" label.color="$BASE")
  elif [[ "$visible" == *" $sid "* ]]; then
    args+=(--set "space.$sid" drawing=on background.color="$SURFACE1" background.border_color="$SURFACE1" label.color="$TEXT")
  elif [[ "$busy" == *" $sid "* ]]; then
    args+=(--set "space.$sid" drawing=on background.color="$MANTLE" background.border_color="$MANTLE" label.color="$OVERLAY1")
  else
    args+=(--set "space.$sid" drawing=off)
  fi
done
sketchybar "${args[@]}"

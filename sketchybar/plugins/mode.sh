#!/bin/bash
# AeroSpace binding mode (resize / exit) in peach, hidden in the main mode
source "$CONFIG_DIR/env.sh"
mode=$(aerospace list-modes --current)
if [ -z "$mode" ] || [ "$mode" = main ]; then
  sketchybar --set "$NAME" drawing=off
else
  sketchybar --set "$NAME" drawing=on label="$mode"
fi

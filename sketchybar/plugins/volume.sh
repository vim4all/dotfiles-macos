#!/bin/bash
# i3status volume: "muted" in yellow (degraded) when muted
source "$CONFIG_DIR/env.sh"
vol=${INFO:-$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)}
muted=$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)
if [ "$muted" = true ]; then
  sketchybar --set "$NAME" icon="󰖁" label="muted" icon.color="$YELLOW" label.color="$YELLOW"
elif [[ "$vol" =~ ^[0-9]+$ ]]; then
  sketchybar --set "$NAME" icon="󰕾" label="$vol%" icon.color="$TEXT" label.color="$TEXT"
else
  sketchybar --set "$NAME" icon="󰖁" label="no audio" icon.color="$OVERLAY1" label.color="$OVERLAY1"
fi

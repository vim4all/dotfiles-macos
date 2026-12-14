#!/bin/bash
# i3status battery "%percentage %remaining"; hidden on Macs without a battery
source "$CONFIG_DIR/env.sh"
info=$(pmset -g batt)
pct=$(grep -Eo '[0-9]+%' <<< "$info" | head -1 | tr -d %)
if [ -z "$pct" ]; then
  sketchybar --set "$NAME" drawing=off --set sep.battery drawing=off; exit 0
fi
left=$(grep -Eo '[0-9]+:[0-9]+ remaining' <<< "$info" | cut -d' ' -f1)
[ "${left:-0:00}" = 0:00 ] && left=""
c=$TEXT
if grep -q 'AC Power' <<< "$info"; then icon="󰂄"
elif [ "$pct" -gt 95 ]; then icon="󰁹"
else icon="󰁾"; [ "$pct" -le 10 ] && c=$RED
fi
sketchybar --set "$NAME" drawing=on icon="$icon" label="$pct%${left:+ $left}" label.color="$c" icon.color="$c" \
           --set sep.battery drawing=on

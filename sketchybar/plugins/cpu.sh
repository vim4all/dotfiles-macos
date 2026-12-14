#!/bin/bash
# i3status cpu_usage: degraded above 40%, bad above 80%
source "$CONFIG_DIR/env.sh"
n=$(sysctl -n hw.logicalcpu)
u=$(ps -A -o %cpu= | awk -v n="$n" '{ s += $1 } END { v = s / n; if (v > 100) v = 100; printf "%d", v }')
c=$TEXT; [ "$u" -gt 40 ] && c=$YELLOW; [ "$u" -gt 80 ] && c=$RED
sketchybar --set "$NAME" label="$(printf '%02d%%' "$u")" label.color="$c" icon.color="$c"

#!/bin/bash
# i3status memory "%used/%total": degraded under 1 GB free, bad under 256 MB
source "$CONFIG_DIR/env.sh"
page=$(pagesize); total=$(sysctl -n hw.memsize)
vm=$(vm_stat)
pages() { awk -F: -v k="$1" '$1 == k { gsub(/[^0-9]/, "", $2); print $2 }' <<< "$vm"; }
used=$(( ( $(pages "Pages active") + $(pages "Pages wired down") + $(pages "Pages occupied by compressor") ) * page ))
free=$(( total - used ))
c=$TEXT; [ "$free" -lt $((1024 ** 3)) ] && c=$YELLOW; [ "$free" -lt $((256 * 1024 ** 2)) ] && c=$RED
label=$(awk -v u="$used" -v t="$total" 'BEGIN { printf "%.1fG/%.1fG", u / 1073741824, t / 1073741824 }')
sketchybar --set "$NAME" label="$label" label.color="$c" icon.color="$c"

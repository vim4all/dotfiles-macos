#!/bin/bash
# Keyboard layout, like i3status-bt.py: EN, UA in blue, PL …
source "$CONFIG_DIR/env.sh"
name=$(defaults read ~/Library/Preferences/com.apple.HIToolbox.plist AppleSelectedInputSources 2>/dev/null |
       awk -F '= ' '/"KeyboardLayout Name"/ { gsub(/[";]/, "", $2); print $2; exit }')
c=$TEXT
case "$name" in
  *Ukrainian*) l=UA; c=$BLUE ;;
  *Polish*) l=PL ;;
  ""|U.S.*|ABC*|British*|*English*|Australian|Canadian) l=EN ;;
  *) l=$(printf '%s' "$name" | cut -c1-2 | tr '[:lower:]' '[:upper:]') ;;
esac
sketchybar --set "$NAME" label="$l" label.color="$c" icon.color="$c"

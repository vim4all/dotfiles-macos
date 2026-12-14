#!/bin/bash
# i3status wireless / ethernet: Wi-Fi name, or the wired IP; red "off" offline.
# (macOS hides the Wi-Fi name from apps without Location access: then "Wi-Fi".)
source "$CONFIG_DIR/env.sh"
iface=$(route -n get default 2>/dev/null | awk '/interface:/ { print $2 }')
if [ -z "$iface" ]; then
  sketchybar --set "$NAME" icon="󰖪" label="off" icon.color="$RED" label.color="$RED"; exit 0
fi
port=$(networksetup -listallhardwareports | awk -v d="$iface" '/^Hardware Port/ { p = $0 } $2 == d { print p }')
if [[ "$port" == *Wi-Fi* ]]; then
  ssid=$(ipconfig getsummary "$iface" 2>/dev/null | awk -F ' SSID : ' '/ SSID : / { print $2; exit }')
  case "$ssid" in ""|"<redacted>") ssid="Wi-Fi" ;; esac
  sketchybar --set "$NAME" icon="" label="$ssid" icon.color="$GREEN" label.color="$GREEN"
else
  sketchybar --set "$NAME" icon="󰈀" label="$(ipconfig getifaddr "$iface")" icon.color="$GREEN" label.color="$GREEN"
fi

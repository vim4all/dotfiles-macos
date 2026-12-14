#!/bin/bash
# Alt+-: i3's `scratchpad show`. Brings the first window from the scratchpad
# (hidden workspace S, where Alt+Shift+- puts windows) to the focused
# workspace, floating; pressed again while that window has focus, it goes back.
set -u
state=~/.cache/aerospace-scratchpad-shown
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)
if [ -n "$focused" ] && [ "$(cat "$state" 2>/dev/null)" = "$focused" ]; then
  aerospace move-node-to-workspace --window-id "$focused" S
  rm -f "$state"
  exit 0
fi
id=$(aerospace list-windows --workspace S --format '%{window-id}' 2>/dev/null | head -1)
[ -n "$id" ] || exit 0
aerospace move-node-to-workspace --window-id "$id" "$(aerospace list-workspaces --focused)"
aerospace layout --window-id "$id" floating
aerospace focus --window-id "$id"
mkdir -p ~/.cache && echo "$id" > "$state"

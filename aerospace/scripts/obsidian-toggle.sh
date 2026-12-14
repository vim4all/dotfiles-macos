#!/bin/bash
# Alt+O: Obsidian as an overlay, like the i3 scratchpad: brought to the
# focused workspace floating, centred, 85% of the screen. Pressed again while
# it has focus, it goes back to the scratchpad (hidden workspace S).
set -u
win() { aerospace list-windows --all --app-bundle-id md.obsidian --format '%{window-id}' 2>/dev/null | head -1; }

ws=$(aerospace list-workspaces --focused)
id=$(win)
if [ -z "$id" ]; then
  open -a Obsidian
  for _ in $(seq 50); do sleep 0.2; id=$(win); [ -n "$id" ] && break; done
  [ -n "$id" ] || exit 1
fi

win_ws=$(aerospace list-windows --all --format '%{window-id} %{workspace}' | awk -v id="$id" '$1 == id { print $2 }')
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)
if [ "$win_ws" = "$ws" ] && [ "$focused" = "$id" ]; then
  aerospace move-node-to-workspace --window-id "$id" S
  exit 0
fi

aerospace move-node-to-workspace --window-id "$id" "$ws"
aerospace layout --window-id "$id" floating
aerospace focus --window-id "$id"

# AeroSpace doesn't place floating windows, so size and centre it here
osascript -l JavaScript <<'JS'
ObjC.import('AppKit');
const scr = $.NSScreen.mainScreen, full = scr.frame, vis = scr.visibleFrame;
const top = full.size.height - (vis.origin.y + vis.size.height);
const w = Math.round(vis.size.width * 0.85), h = Math.round(vis.size.height * 0.85);
const x = Math.round(vis.origin.x + (vis.size.width - w) / 2), y = Math.round(top + (vis.size.height - h) / 2);
const win = Application('System Events').processes.byName('Obsidian').windows[0];
win.position = [x, y];
win.size = [w, h];
JS

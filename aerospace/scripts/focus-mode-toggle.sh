#!/bin/bash
# Alt+Space: i3's `focus mode_toggle`. Focus goes from a tiled window to the
# floating ones on this workspace, or from a floating one back to the tiles.
set -u
ws=$(aerospace list-workspaces --focused)
me=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null)
mine=$(aerospace list-windows --focused --format '%{window-layout}' 2>/dev/null)
want=floating; [ "$mine" = floating ] && want=tiling
id=$(aerospace list-windows --workspace "$ws" --format '%{window-id} %{window-layout}' 2>/dev/null |
  awk -v me="$me" -v want="$want" '$1 != me && (want == "floating" ? $2 == "floating" : $2 != "floating") { print $1; exit }')
[ -n "$id" ] && aerospace focus --window-id "$id"

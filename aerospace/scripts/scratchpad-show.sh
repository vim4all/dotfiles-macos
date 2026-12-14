#!/bin/bash
# Alt+-: bring the first window from the scratchpad (hidden workspace S, where
# Alt+Shift+- puts windows) to the focused workspace, floating, like i3's
# `scratchpad show`.
set -u
id=$(aerospace list-windows --workspace S --format '%{window-id}' 2>/dev/null | head -1)
[ -n "$id" ] || exit 0
aerospace move-node-to-workspace --window-id "$id" "$(aerospace list-workspaces --focused)"
aerospace layout --window-id "$id" floating
aerospace focus --window-id "$id"

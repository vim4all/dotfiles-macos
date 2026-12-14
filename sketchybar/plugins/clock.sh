#!/bin/bash
# i3status: tztime local "%a %Y-%m-%d %H:%M:%S"
sketchybar --set "$NAME" label="$(LC_TIME=C date '+%a %Y-%m-%d  %H:%M:%S')"

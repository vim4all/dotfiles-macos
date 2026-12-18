#!/bin/bash
# Item `desk` (hidden): focus mode · inbox · break nudge · Pomodoro, all in desk.py
source "$CONFIG_DIR/env.sh"
exec python3 "$CONFIG_DIR/plugins/desk.py"

#!/bin/bash
# Clicks on desk.py's items: desk-click.sh focus|inbox|nudge|pom ($BUTTON: left / right)
source "$CONFIG_DIR/env.sh"
POM="$HOME/.config/tmux_workspaces/pom.py"
VAULT="${OBSIDIAN_VAULT:-$HOME/Documents/RemoteKnowledgeBase}"
case "$1:${BUTTON:-left}" in
  focus:*)     ~/.config/aerospace/scripts/focus-mode.sh off ;;
  inbox:right) open "obsidian://open?vault=$(basename "$VAULT")&file=99_Input%2FInbox" ;;
  inbox:*)     ~/.config/aerospace/scripts/quick-capture.sh ;;
  nudge:right) mkdir -p ~/.cache && touch ~/.cache/nudge-reset ;;  # "I just had a break"
  nudge:*)     python3 "$POM" start ;;
  pom:right)   python3 "$POM" skip ;;
  pom:*)       python3 "$POM" toggle ;;
esac
sketchybar --trigger desk_update

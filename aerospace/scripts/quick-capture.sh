#!/bin/bash
# Alt+N: type a line, it's appended to the Obsidian inbox (99_Input/Inbox.md)
# with a timestamp, the same format as on i3 and Windows. Esc cancels.
# Vault: $OBSIDIAN_VAULT, else ~/Documents/RemoteKnowledgeBase (as on Linux).
set -u
VAULT="${OBSIDIAN_VAULT:-$HOME/Documents/RemoteKnowledgeBase}"
INBOX="$VAULT/99_Input/Inbox.md"

text=$(osascript 2>/dev/null <<'AS'
tell application "System Events"
  activate
  text returned of (display dialog "→ 99_Input/Inbox.md" default answer "" with title "Quick capture" buttons {"Cancel", "Capture"} default button "Capture" cancel button "Cancel")
end tell
AS
) || exit 0
[ -z "$text" ] && exit 0

mkdir -p "$(dirname "$INBOX")"
[ -f "$INBOX" ] || printf '# Inbox\n\n' > "$INBOX"
printf -- '- %s %s\n' "$(date '+%Y-%m-%d %H:%M')" "$text" >> "$INBOX"
osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Captured"' -e 'end run' "$text"

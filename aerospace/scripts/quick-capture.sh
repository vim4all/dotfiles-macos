#!/bin/bash
# Alt+N: type a line, it's appended to the Obsidian inbox (99_Input/Inbox.md)
# with a timestamp, the same format as on i3 and Windows. Like rofi on i3: a
# small floating kitty with fzf as the input line (Catppuccin), the latest
# inbox lines under it. Enter saves, Esc cancels.
# Vault: $OBSIDIAN_VAULT, else ~/Documents/RemoteKnowledgeBase (as on Linux).
#   quick-capture.sh            open the kitty window (Alt+N)
#   quick-capture.sh --tty      the prompt, in the current terminal
#   quick-capture.sh --add TEXT append TEXT without asking
set -u
VAULT="${OBSIDIAN_VAULT:-$HOME/Documents/RemoteKnowledgeBase}"
INBOX="$VAULT/99_Input/Inbox.md"

add() {
  [ -z "$1" ] && return 0
  mkdir -p "$(dirname "$INBOX")"
  [ -f "$INBOX" ] || printf '# Inbox\n\n' > "$INBOX"
  printf -- '- %s %s\n' "$(date '+%Y-%m-%d %H:%M')" "$1" >> "$INBOX"
  osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Captured"' -e 'end run' "$1" 2>/dev/null
}

case "${1:-}" in
  --add) add "${2:-}"; exit 0 ;;
  --tty) ;;
  *) exec open -na kitty --args --title "Quick capture" -o remember_window_size=no \
       -o initial_window_width=90c -o initial_window_height=14c "$(command -v bash)" "$0" --tty ;;
esac

# The latest lines of the inbox, newest first, for context only (--disabled:
# typing doesn't filter them, and Enter always takes what was typed)
recent() { [ -f "$INBOX" ] && grep '^- ' "$INBOX" | tail -n 10 | awk '{ l[NR] = $0 } END { for (i = NR; i > 0; i--) print l[i] }' || true; }
text=$(recent | fzf --disabled --print-query --bind 'enter:print-query' --no-sort \
  --layout=reverse --info=hidden --pointer=' ' --gutter=' ' --prompt 'capture ▸ ' \
  --header "→ ${INBOX#"$VAULT"/}   Enter saves · Esc cancels" \
  --color='bg+:-1,fg:#6c7086,fg+:#6c7086,hl:#6c7086,hl+:#6c7086,header:#89b4fa,prompt:#cba6f7,query:#cdd6f4,border:#cba6f7' \
  --border=rounded --border-label ' Quick capture ' --border-label-pos=3) || exit 0
add "$text"

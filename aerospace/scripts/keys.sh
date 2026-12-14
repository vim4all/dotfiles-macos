#!/bin/bash
# Alt+/: searchable list of the AeroSpace keys, in a floating kitty window.
# Descriptions come from ~/.aerospace.toml: the text after "→" in the comment
# above a binding, else the binding's own command.
set -u
if [ "${1:-}" != --list ]; then
  exec open -na kitty --args --title "AeroSpace keys" -o remember_window_size=no \
    -o initial_window_width=110c -o initial_window_height=32c "$(command -v bash)" "$0" --list
fi

python3 - "$HOME/.aerospace.toml" <<'PY' | fzf --ansi --layout=reverse --no-sort --prompt 'keys> ' --info=hidden
import re, sys
KEY, OFF = "\033[38;2;137;180;250m", "\033[0m"
section, desc, rows = "", None, []
for line in open(sys.argv[1], encoding="utf-8"):
    t = line.strip()
    if not t:
        desc = None
    elif t.startswith("["):
        section, desc = t.strip("[]"), None
    elif t.startswith("#"):
        m = re.search(r"→\s*(.+)", t)
        desc = m.group(1).strip() if m else None
    elif section in ("mode.main.binding", "mode.resize.binding"):
        m = re.match(r"([\w-]+)\s*=\s*(.+)", t)
        if not m:
            continue
        val, _, note = m.group(2).partition("  #")
        cmd = ", ".join(re.findall(r"'([^']*)'", val)) or val.strip("'\"")
        text = desc or (note.strip() + " — " if note.strip() else "") + cmd
        key = "+".join(p.capitalize() for p in m.group(1).split("-"))
        if section == "mode.resize.binding":
            key = "resize: " + key
        rows.append(f"{KEY}{key:<22}{OFF} {text}")
        desc = None
print("\n".join(rows))
PY

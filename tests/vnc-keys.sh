#!/bin/bash
# Desktop workflow only: over VNC, macOS's Screen Sharing receives the PC's Alt
# key as Cmd (and nothing reaches it as Option). So on the runner, give every
# alt-… binding a cmd-… twin in a copy of the config, which ~/.aerospace.toml
# then points to. Cmd+C / Cmd+V stay copy and paste (no twins for alt-c, alt-v).
set -eu
# The repo's file, not ~/.aerospace.toml: after a first run that is our copy
src="$(cd "$(dirname "$0")/.." && pwd)/aerospace/.aerospace.toml"
out=~/.aerospace-vnc.toml
python3 - "$src" "$out" <<'PY'
import re, sys
skip = {"c", "v"}                      # keep Cmd+C / Cmd+V for copy and paste
lines, out = open(sys.argv[1], encoding="utf-8").read().splitlines(), []
for line in lines:
    out.append(line)
    m = re.match(r"(\s*)alt-((?:shift-)?)([\w-]+?)(\s*=.*)$", line)
    if m and m.group(3) not in skip:
        out.append(f"{m.group(1)}cmd-{m.group(2)}{m.group(3)}{m.group(4)}")
open(sys.argv[2], "w", encoding="utf-8").write("\n".join(out) + "\n")
PY
ln -sfn "$out" ~/.aerospace.toml
aerospace reload-config 2>/dev/null || true
echo "AeroSpace: $(grep -c '^cmd-' "$out") cmd-… twins of the alt-… keys (VNC sends Alt as Cmd)"

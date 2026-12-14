#!/bin/bash
# CI: syntax, shellcheck, TOML and the three-platform key check.
# Run from this repo's root, with the Linux repo cloned next to it as ../dotfiles.
set -eu
for f in install.sh sync.sh tweaks.sh aerospace/scripts/*.sh sketchybar/sketchybarrc sketchybar/env.sh sketchybar/plugins/*.sh tests/*.sh; do bash -n "$f"; done
command -v shellcheck >/dev/null || brew install shellcheck
shellcheck --version | sed -n 2p
shellcheck -S warning install.sh tweaks.sh aerospace/scripts/*.sh tests/*.sh
shellcheck -S warning -e SC1091,SC2034 sketchybar/sketchybarrc sketchybar/env.sh sketchybar/plugins/*.sh
python3 -c "import tomllib; tomllib.load(open('aerospace/.aerospace.toml','rb')); print('TOML ok')"
python3 ../dotfiles/tools/keymap-check.py --root ..

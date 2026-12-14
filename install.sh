#!/bin/bash
# Set up these dotfiles on macOS.
#   ./install.sh            link ~/.aerospace.toml, its scripts and SketchyBar to this repo, apply tweaks.sh
#   ./install.sh --deps     also install AeroSpace, JankyBorders, SketchyBar, kitty, Raycast, the CLI tools and VimCommander
#   ./install.sh --shared   also link tmux, nvim, git, kitty, keys from the Linux repo (found by ./sync.sh)
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"

DEPS=0 SHARED=0
for a in "$@"; do
  case "$a" in
    --deps) DEPS=1 ;;
    --shared) SHARED=1 ;;
    -h|--help) sed -n 2,5p "$0"; exit 0 ;;
    *) echo "unknown option: $a"; exit 1 ;;
  esac
done

if [ "$DEPS" = 1 ]; then
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
  brew install --cask nikitabobko/tap/aerospace kitty raycast font-jetbrains-mono-nerd-font
  brew install FelixKratz/formulae/borders FelixKratz/formulae/sketchybar media-control tmux neovim \
    fzf fd bat ripgrep zoxide lazygit vifm stow git-delta direnv bash pipx
  # VimCommander (Alt+C), from its repo
  command -v vimcommander >/dev/null || pipx install git+https://github.com/vim4all/VimCommander.git
  [ -d ~/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

# Never overwrite a real file: stop and say which one is in the way
link() {
  local src="$PWD/$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    echo "$dst already exists (a real file) — move it away and run again"; exit 1
  fi
  ln -sfn "$src" "$dst"
  echo "linked $dst"
}
link aerospace/.aerospace.toml ~/.aerospace.toml
mkdir -p ~/.config/aerospace
link aerospace/scripts ~/.config/aerospace/scripts
link sketchybar ~/.config/sketchybar
# AeroSpace starts SketchyBar; if it's already running, load the config again
pgrep -x sketchybar >/dev/null && sketchybar --reload
./tweaks.sh

if [ "$SHARED" = 1 ]; then
  linux=""
  for d in ../linux ../dotfiles; do [ -f "$d/install.sh" ] && [ -d "$d/tmux" ] && linux=$(cd "$d" && pwd) && break; done
  [ -n "$linux" ] || { echo "Linux repo not found next to this one — run ./sync.sh --clone first"; exit 1; }
  command -v stow >/dev/null || { echo "stow is missing: ./install.sh --deps"; exit 1; }
  git -C "$linux" submodule update --init --recursive
  # The parts of the Linux repo that work on macOS as-is; bash/i3/... stay Linux-only
  PKGS=(tmux tmux_workspaces nvim git kitty keys)
  if ! stow --no --verbose=0 -d "$linux" -t "$HOME" "${PKGS[@]}" 2>/tmp/stow-check.$$; then
    echo "These files already exist in \$HOME — move them away and run again:"
    grep -E "existing target|cannot stow" /tmp/stow-check.$$ || cat /tmp/stow-check.$$
    rm -f /tmp/stow-check.$$; exit 1
  fi
  rm -f /tmp/stow-check.$$
  stow --restow -d "$linux" -t "$HOME" "${PKGS[@]}"
  echo "linked from $linux: ${PKGS[*]}"
  [ -f ~/.gitconfig.local ] || printf '[user]\n\tname = %s\n\temail = %s\n' "$(whoami)" "you@example.com" > ~/.gitconfig.local
fi

cat <<'EOF'

By hand (macOS has no stable command line for these):
  - Raycast: hotkey Option+D (the program picker, like Alt+D on i3 / GlazeWM)
  - System Settings → Keyboard → Shortcuts → Mission Control: turn off Ctrl+arrows
  - System Settings → Privacy & Security → Accessibility: allow AeroSpace
  - Raycast: keep its Clipboard History extension on (Alt+Shift+V opens it)
  - tmux plugins: open tmux and press Ctrl+a I
EOF

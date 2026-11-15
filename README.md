# dotfiles · macOS

The macOS side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the
[Windows ones](https://github.com/vim4all/dotfiles-windows) (GlazeWM). Draft — written before the Mac arrived; test and adjust.

| Linux (i3) | macOS | Config |
|---|---|---|
| i3 | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | `aerospace/.aerospace.toml` → `~/.aerospace.toml` |
| i3 borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | started by AeroSpace |
| rofi (`Alt+D`) | Raycast, hotkey `Option+D` | Raycast settings |
| kitty, tmux, nvim, bash | the same, from the Linux repo | see below |
| i3status | menu bar (SketchyBar later, maybe) | — |

## Key rules (same on all three platforms)

| Modifier | Layer | For |
|---|---|---|
| `Option` (= Alt) | desktop (AeroSpace) | windows, workspaces, apps |
| `Ctrl+H J K L` | tmux + nvim | moving between panes and nvim splits |
| `Ctrl+a`, then a letter | my tools (tmux) | lazygit, files, scripts … |
| `Ctrl+a`, then `Ctrl`+letter | tmux itself | windows, splits, sessions |
| `Cmd` | macOS and apps | copy, paste, quit … unchanged |

The AeroSpace keys match GlazeWM / i3 (see `aerospace/.aerospace.toml`);
`Option+W` / `Option+S` give accordion layouts, the closest thing to i3's
tabbed / stacking.

## Install

Needs [Homebrew](https://brew.sh).

```bash
git clone https://github.com/vim4all/dotfiles-macos.git ~/dotfiles-macos
cd ~/dotfiles-macos
./sync.sh --clone           # the Linux and Windows repos next to it (~/dotfiles, ~/dotfiles-windows)
./install.sh --deps --shared
```

| Command | Does |
|---|---|
| `./install.sh` | link `~/.aerospace.toml` to this repo |
| `./install.sh --deps` | install AeroSpace, JankyBorders, kitty, Raycast, the Nerd Font and the CLI tools first (brew) |
| `./install.sh --shared` | link `tmux`, `tmux_workspaces`, `nvim`, `git`, `kitty`, `keys` from the Linux repo with stow |

Like the Linux installer, it never overwrites a real file: it names the one in the way and stops.

By hand afterwards:

- **Raycast:** hotkey `Option+D` (the program picker).
- **Privacy & Security → Accessibility:** allow AeroSpace.
- **Keyboard → Shortcuts → Mission Control:** turn off `Ctrl+←/→/↑/↓`, so
  Ctrl+arrows reach the shell (word moves).
- **Keyboard layout:** macOS switches input sources with `Ctrl+Space`
  (nothing in these keys uses it).
- **tmux plugins:** open tmux, press `Ctrl+a I`.

kitty uses the Linux repo's `kitty.conf`, which includes `macos.conf` on a Mac:
left Option = Alt in the terminal, right Option still types special characters.
`bash` and the Linux `install.sh` assume Ubuntu (apt, fdfind, batcat, xclip), so they
are not linked here; macOS uses zsh by default.

## Keeping the three repos in step

```bash
./sync.sh          # pull all three repos, list commits not pushed, check the Alt keys match
./sync.sh --push   # also push the clean ones that are ahead
```

`sync.sh` is the same file as in the Linux repo. The key check lists `Alt` keys that are
not bound in i3, GlazeWM and AeroSpace alike (`../dotfiles/tools/keymap-check.py --all`
for the full table). More in the Linux README's
[Three platforms](https://github.com/vim4all/dotfiles#three-platforms).

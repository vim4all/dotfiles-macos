# dotfiles · macOS

The macOS side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the Windows ones
(GlazeWM). Draft — written before the Mac arrived; test and adjust.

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

## Setup checklist

```bash
brew install --cask nikitabobko/tap/aerospace kitty raycast
brew install FelixKratz/formulae/borders tmux neovim fzf fd bat ripgrep zoxide lazygit vifm stow
ln -s "$PWD/aerospace/.aerospace.toml" ~/.aerospace.toml
```

- **System Settings → Keyboard → Shortcuts → Mission Control:** turn off
  `Ctrl+←/→/↑/↓`, so Ctrl+arrows reach the shell (word moves).
- **Keyboard layout:** macOS switches input sources with `Ctrl+Space`
  (nothing in these keys uses it).
- **kitty:** use the Linux repo's `kitty.conf`, plus `macos_option_as_alt left`
  (left Option = Alt in the terminal, right Option still types special characters).
- **Linux repo on the Mac:** `tmux`, `nvim`, `git`, `tmux_workspaces` packages
  work as-is with stow. `bash` and `install.sh` assume Ubuntu (apt, fdfind,
  batcat, xclip) and need a macOS branch first.

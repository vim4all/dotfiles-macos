# dotfiles · macOS

The macOS side of my desktop: the same keys and look as the
[Linux dotfiles](https://github.com/vim4all/dotfiles) (i3) and the
[Windows ones](https://github.com/vim4all/dotfiles-windows) (GlazeWM). Not yet used on a Mac of my own: the
[macOS workflow](.github/workflows/macos.yml) installs it on GitHub's macOS runner, starts AeroSpace and presses
some of the keys on every push (screenshots are kept with each run).

| Linux (i3) | macOS | Config |
|---|---|---|
| i3 | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | `aerospace/.aerospace.toml` → `~/.aerospace.toml` |
| i3 borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | started by AeroSpace |
| rofi (`Alt+D`) | Raycast, hotkey `Option+D` | Raycast settings |
| kitty, tmux, nvim, bash | the same, from the Linux repo | see below |
| i3bar + i3status | [SketchyBar](https://github.com/FelixKratz/SketchyBar): same blocks and colours; the macOS menu bar auto-hides | `sketchybar/` → `~/.config/sketchybar` |

## Key rules (same on all three platforms)

| Modifier | Layer | For |
|---|---|---|
| `Option` (= Alt) | desktop (AeroSpace) | windows, workspaces, apps |
| `Ctrl+H J K L` | tmux + nvim | moving between panes and nvim splits |
| `Ctrl+a`, then a letter | my tools (tmux) | lazygit, files, scripts … |
| `Ctrl+a`, then `Ctrl`+letter | tmux itself | windows, splits, sessions |
| `Cmd` | macOS and apps | copy, paste, quit … unchanged |

The AeroSpace keys match GlazeWM / i3 (see `aerospace/.aerospace.toml`; `Option+/` lists them);
`Option+W` / `Option+S` give accordion layouts, the closest thing to i3's
tabbed / stacking.

| Key | Does | How |
|---|---|---|
| `Option+D` | program picker | Raycast |
| `Option+Tab` | window picker | Raycast Switch Windows |
| `Option+P` / `Option+Shift+P` | project picker → tmux dev workspace with Claude | kitty + `dev-picker.sh --tty` from the Linux repo |
| `Option+C` | VimCommander | `pipx install` (done by `--deps`) |
| `Option+O` | Obsidian overlay: floating, centred, 85%; again hides it | `scripts/obsidian-toggle.sh` |
| `Option+N` | quick capture: one line into the Obsidian inbox (fzf in a floating kitty, latest lines below) | `scripts/quick-capture.sh`; vault: `$OBSIDIAN_VAULT`, else `~/Documents/RemoteKnowledgeBase` |
| `Option+Shift+-` / `Option+-` | scratchpad: hide window / bring it back (again: hides it) | hidden workspace `S`, `scripts/scratchpad-show.sh` |
| `Option+Space` | focus: tiled ↔ floating windows | `scripts/focus-mode-toggle.sh` |
| `Option+Esc` | back to the previous **window**, on any workspace (again: return) | `focus-back-and-forth` |
| `Option+Shift+F` | focus mode: fullscreen + Do Not Disturb + a Pomodoro; off on the same key, or by itself when the work phase ends (or after 3 h) | `scripts/focus-mode.sh`; Do Not Disturb needs two shortcuts in the Shortcuts app, `Focus mode on` / `Focus mode off`, each one "Set Focus" action (see the script) |
| `Option+/` | searchable list of these keys | `scripts/keys.sh` (fzf in a floating kitty) |
| `` Option+` `` | next keyboard layout | sends `Ctrl+Space` |
| `Option+Shift+V` | clipboard history | Raycast Clipboard History |
| `Option+Shift+M` | media play/pause | `media-control` (brew) |
| `Option+Shift+S` | area screenshot to the clipboard | `screencapture -ic` |
| `Option+Shift+X` | lock | `Ctrl+Cmd+Q` |
| `Option+F7` / `Option+F8` | Displays / Bluetooth settings | System Settings |
| `Option+Backspace` | Notification Centre | `scripts/notification-center.sh` |
| `Option+Shift+E` | quit AeroSpace: `E` confirms, `Esc` cancels | mode `exit` |
| `Option+Shift+Esc` | pause all AeroSpace keys until pressed again (VNC, VMs, remote desktops) | mode `passthrough` |

Windows are sent to the same workspaces as on i3: chat apps to 5, media to 6, EDA tools to 7;
5 and 7 open as an accordion (i3: tabbed). Workspaces exist only while they hold windows, as on i3
(`config-version = 2`), and the desktop gets the same Catppuccin wallpaper.

SketchyBar shows the i3 bar's extra blocks when there is something to show (`plugins/desk.py`;
click them): `󰂛 focus 12m` (click: end it) · `󰚇 3` lines in the Obsidian inbox (click: capture,
right click: open it) · `󰥔 52m` minutes without a break, from 30 (a notification at 50, then
every 20; click: start a Pomodoro, right click: I just had one) · `󰔟 10:00 ▰▰▰▰▱▱` the Pomodoro
(`pom.py` from the Linux repo), green → yellow → red as it runs out (click: start / pause, right
click: skip).

Not available on macOS: focus parent (`Alt+A`), closing all notifications; `gdrive` and `ytm` are Linux-only.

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
| `./install.sh` | link `~/.aerospace.toml`, `~/.config/aerospace/scripts` and `~/.config/sketchybar` to this repo, run `tweaks.sh` |
| `./install.sh --deps` | install AeroSpace, JankyBorders, SketchyBar, kitty, Raycast, the Nerd Font, the CLI tools and VimCommander first (brew, pipx) |
| `./install.sh --shared` | link `bash`, `tmux`, `tmux_workspaces`, `nvim`, `git`, `kitty`, `keys`, `clip` from the Linux repo with stow, and make Homebrew's bash the login shell (asks for your password) |

Like the Linux installer, it never overwrites a real file: it names the one in the way and stops.

`tweaks.sh` (like `tweaks.ps1` on Windows): fast key repeat with no accent picker on held
keys, no window animations, the Dock and the menu bar auto-hidden (SketchyBar takes the menu bar's
place; move the mouse to the top edge for an app's menus), the i3 wallpaper. Log out and in once for key repeat.

By hand afterwards:

- **Raycast:** keep its hotkey off `Option+D` (AeroSpace opens Raycast on that key), and keep its Clipboard History extension on.
- **Privacy & Security → Accessibility:** allow AeroSpace.
- **Keyboard → Shortcuts → Mission Control:** turn off `Ctrl+←/→/↑/↓`, so
  Ctrl+arrows reach the shell (word moves).
- **Keyboard layout:** macOS switches input sources with `Ctrl+Space`
  (nothing in these keys uses it).
- **tmux plugins:** open tmux, press `Ctrl+a I`.

kitty uses the Linux repo's `kitty.conf`, which includes `macos.conf` on a Mac:
left Option = Alt in the terminal, right Option still types special characters.
The shell is the Linux `bash` config (prompt, history, fzf, zoxide, aliases), run by Homebrew's
bash 5: `env.sh` puts Homebrew ahead of Apple's tools, `ls` colours come from BSD `ls`, and
`clip` (tmux `y`, nvim) uses `pbcopy` / `pbpaste`. Machine-only lines go in `~/.bashrc.local`.
The Linux `install.sh` assumes Ubuntu (apt) and isn't used here.

## Testing without a Mac: GitHub's macOS runner

- **Every push:** [`macos.yml`](.github/workflows/macos.yml) runs `install.sh --deps --shared`
  on a GitHub Mac, starts AeroSpace and presses keys (`tests/ci-smoke.sh`); a failing
  step's output shows up as an annotation on the run.
- **By hand, a desktop over VNC:** [`desktop.yml`](.github/workflows/desktop.yml)
  (Actions → Desktop → Run workflow). The Mac joins your tailnet and turns on Screen
  Sharing; connect a VNC viewer to the `100.x.x.x:5900` address the run prints, user
  `runner`, password = the `VNC_PASSWORD` secret. Needs two repo secrets:
  `TS_AUTHKEY` (a reusable, ephemeral Tailscale **auth** key, `tskey-auth-…`) and
  `VNC_PASSWORD` (8 characters). Cancel the run to end it; the Mac is wiped.
  - **From a shell instead:** give the run your public SSH key (`ssh_key` input), then
    `ssh runner@<100.x address>`. Commands that need the desktop (AeroSpace, keys pressed
    with `osascript`, `screencapture`) go through `~/.desktop-queue/`: drop a `<name>.sh`
    there and read `<name>.out` once `<name>.done` appears (sshd itself has no desktop
    permissions, and granting it some broke AeroSpace's).
  - Pick `macos-15` (Apple silicon): Homebrew has no prebuilt packages for Intel,
    so `macos-15-intel` compiles everything and takes over an hour.
  - Without install ticked it's ready in ~2 minutes, with it in ~10.
  - kitty can't open windows there (the virtual Mac has no OpenGL 3.3): use Terminal.
  - On Windows, pause GlazeWM (`Alt+Shift+Escape`) so Alt keys reach the Mac.
  - Screen Sharing receives the PC's Alt as Cmd (nothing arrives as Option), so on the
    runner `tests/vnc-keys.sh` gives each `alt-…` binding a `cmd-…` twin: press Alt as
    usual. Not for `C` and `V` (Cmd+C / Cmd+V stay copy and paste).
  - The VNC cursor is a small dot: in TigerVNC untick Options → Input → "Show dot when no cursor".
  - Don't press `Option+Shift+X` (lock) unless you know the password you set.

## Keeping the three repos in step

```bash
./sync.sh          # pull all three repos, list commits not pushed, check the Alt keys match
./sync.sh --push   # also push the clean ones that are ahead
```

`sync.sh` is the same file as in the Linux repo. The key check lists `Alt` keys that are
not bound in i3, GlazeWM and AeroSpace alike (`../dotfiles/tools/keymap-check.py --all`
for the full table). More in the Linux README's
[Three platforms](https://github.com/vim4all/dotfiles#three-platforms).

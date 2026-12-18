#!/bin/bash
# macOS settings for a keyboard-driven tiling desktop, like tweaks.ps1 on Windows.
# Per user, no sudo; undo any of them with `defaults delete <domain> <key>`.
set -euo pipefail

# Key repeat: start after ~225 ms, then as fast as macOS allows, and repeat
# instead of showing the accent picker when a key is held (hjkl in vim)
defaults write -g InitialKeyRepeat -int 15
defaults write -g KeyRepeat -int 2
defaults write -g ApplePressAndHoldEnabled -bool false

# No window open/close animations
defaults write -g NSAutomaticWindowAnimationsEnabled -bool false

# Dock: hidden until the mouse reaches it, no delay (Windows: auto-hidden taskbar)
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.15
# Mission Control groups windows by app, so AeroSpace's windows stay readable there
defaults write com.apple.dock expose-group-apps -bool true
killall Dock 2>/dev/null || true

# Menu bar: hidden until the mouse reaches the top, so SketchyBar (the i3 bar)
# takes its place. System Events applies it at once; asks once to allow it.
osascript -e 'tell application "System Events" to tell dock preferences to set autohide menu bar to true' 2>/dev/null \
  || defaults write -g _HIHideMenuBar -bool true

# Wallpaper: the same Catppuccin picture as i3 (feh) on Linux
w=~/Pictures/wallpapers/astronaut-station.png
[ -s "$w" ] || curl -sfL --create-dirs -o "$w" \
  https://raw.githubusercontent.com/orangci/walls-catppuccin-mocha/master/space.png || true
[ -s "$w" ] && osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$w\"" 2>/dev/null || true

echo "macOS tweaks: key repeat, no window animations, Dock and menu bar auto-hidden, wallpaper (log out and in for key repeat)"

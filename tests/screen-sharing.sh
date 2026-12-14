#!/bin/bash
# CI only (GitHub macOS runner): turn on Screen Sharing (macOS's VNC server)
# with a VNC password, then check that it listens on port 5900.
#   VNC_PASSWORD=… tests/screen-sharing.sh     (VNC passwords use 8 characters at most)
set -u
[ -n "${VNC_PASSWORD:-}" ] || { echo "VNC_PASSWORD is not set"; exit 1; }
# The runner user ("runner") gets the same password, so viewers that ask for a
# user name (Apple's own login) work too, and so does the lock screen
sudo dscl . -passwd /Users/runner "$VNC_PASSWORD" 2>/dev/null || echo "could not set the runner user's password"
# Show the console (the runner's logged-in desktop) instead of a separate,
# black virtual session, and keep the display awake
sudo defaults write /Library/Preferences/com.apple.RemoteManagement VNCAlwaysStartOnConsole -bool true
sudo pmset -a displaysleep 0 sleep 0 2>/dev/null
nohup caffeinate -dimsu >/dev/null 2>&1 &
ks=/System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart
sudo "$ks" -activate -configure -access -on -privs -all -restart -agent \
  -clientopts -setvnclegacy -vnclegacy yes -setvncpw -vncpw "$VNC_PASSWORD" >/dev/null || echo "kickstart failed"
sudo launchctl enable system/com.apple.screensharing 2>/dev/null
sudo launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.screensharing.plist 2>/dev/null
for _ in $(seq 20); do nc -z 127.0.0.1 5900 2>/dev/null && { echo "Screen Sharing listens on 5900"; exit 0; }; sleep 1; done
echo "Screen Sharing is not listening on 5900"
exit 1

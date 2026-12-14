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
defaults -currentHost write com.apple.screensaver idleTime -int 0   # no screen saver
# Screen Sharing's own processes need Screen Recording (else they send a black
# picture) and Accessibility / PostEvent (to type and click). System Settings
# grants these when Screen Sharing is turned on there; from a script it
# doesn't, so write them to the TCC database as for AeroSpace.
db="/Library/Application Support/com.apple.TCC/TCC.db"
rm_dir=/System/Library/CoreServices/RemoteManagement
for svc in kTCCServiceScreenCapture kTCCServiceAccessibility kTCCServicePostEvent; do
  for client in com.apple.screensharing.agent com.apple.RemoteDesktopAgent \
      "$rm_dir/ARDAgent.app/Contents/MacOS/ARDAgent" \
      "$rm_dir/screensharingd.bundle/Contents/MacOS/screensharingd" \
      "$rm_dir/ScreensharingAgent.bundle/Contents/MacOS/ScreensharingAgent"; do
    type=0; [ "${client#/}" != "$client" ] && type=1
    sudo sqlite3 "$db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) VALUES ('$svc', '$client', $type, 2, 4, 1, 'UNUSED', 0);" 2>/dev/null \
      || echo "could not grant $svc to $client"
  done
done

ks=/System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart
sudo "$ks" -activate -configure -access -on -privs -all -restart -agent \
  -clientopts -setvnclegacy -vnclegacy yes -setvncpw -vncpw "$VNC_PASSWORD" >/dev/null || echo "kickstart failed"
sudo launchctl enable system/com.apple.screensharing 2>/dev/null
sudo launchctl bootstrap system /System/Library/LaunchDaemons/com.apple.screensharing.plist 2>/dev/null
for _ in $(seq 20); do nc -z 127.0.0.1 5900 2>/dev/null && { echo "Screen Sharing listens on 5900"; exit 0; }; sleep 1; done
echo "Screen Sharing is not listening on 5900"
exit 1

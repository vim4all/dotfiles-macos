#!/bin/bash
# CI only (GitHub macOS runner): pre-answer the macOS permission prompts that a
# person would click "Allow" on once, by writing the TCC databases, as the
# runner image does for its own tools. Never run this on a real Mac.
#  - Accessibility for AeroSpace and osascript (window control, key presses)
#  - Automation of System Events for AeroSpace, osascript and Terminal
#    (scripts started from AeroSpace keys, e.g. Alt+N quick capture)
sys_db="/Library/Application Support/com.apple.TCC/TCC.db"
user_db="$HOME/Library/Application Support/com.apple.TCC/TCC.db"
kind() { [ "${1#/}" != "$1" ] && echo 1 || echo 0; }   # path=1, bundle id=0

for client in bobko.aerospace /usr/bin/osascript; do
  sudo sqlite3 "$sys_db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) VALUES ('kTCCServiceAccessibility', '$client', $(kind "$client"), 2, 4, 1, 'UNUSED', 0);" \
    || echo "could not grant Accessibility to $client"
done

for client in bobko.aerospace /usr/bin/osascript com.apple.Terminal; do
  for db in "$user_db" "$sys_db"; do
    [ -f "$db" ] || continue
    sudo sqlite3 "$db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier_type, indirect_object_identifier, flags) VALUES ('kTCCServiceAppleEvents', '$client', $(kind "$client"), 2, 3, 1, 0, 'com.apple.systemevents', 0);" \
      || echo "could not grant Automation (System Events) to $client in $db"
  done
done

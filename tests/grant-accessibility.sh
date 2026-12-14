#!/bin/bash
# CI only (GitHub macOS runner): give AeroSpace and osascript the Accessibility
# permission by writing the system TCC database, as the runner image does for
# its own tools. Never run this on a real Mac.
db="/Library/Application Support/com.apple.TCC/TCC.db"
for client in bobko.aerospace /usr/bin/osascript; do
  type=0; [ "${client#/}" != "$client" ] && type=1
  sudo sqlite3 "$db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) VALUES ('kTCCServiceAccessibility', '$client', $type, 2, 4, 1, 'UNUSED', 0);" \
    || echo "could not grant Accessibility to $client"
done

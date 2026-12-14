#!/bin/bash
# Desktop workflow only: turn on Remote Login (sshd) for the runner user with
# the public key given to the run, so the Mac can be driven from a shell over
# the tailnet too (ssh runner@<tailscale ip>). Keys pressed from there go
# through System Events and arrive as real Option, unlike VNC's Alt-as-Cmd.
#   SSH_KEY='ssh-ed25519 AAAA…' tests/remote-login.sh
set -u
[ -n "${SSH_KEY:-}" ] || { echo "no SSH_KEY given: Remote Login stays as it is"; exit 0; }
mkdir -p ~/.ssh && chmod 700 ~/.ssh
printf '%s\n' "$SSH_KEY" >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
sudo launchctl enable system/com.openssh.sshd 2>/dev/null
sudo launchctl bootstrap system /System/Library/LaunchDaemons/ssh.plist 2>/dev/null
# Commands run over ssh are children of sshd: let them take screenshots and
# press keys like the desktop's own processes (same TCC grants as the CI ones)
db="/Library/Application Support/com.apple.TCC/TCC.db"
for svc in kTCCServiceScreenCapture kTCCServiceAccessibility kTCCServicePostEvent; do
  for client in /usr/libexec/sshd-keygen-wrapper /usr/sbin/sshd /bin/bash /bin/zsh /usr/bin/osascript; do
    sudo sqlite3 "$db" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) VALUES ('$svc', '$client', 1, 2, 4, 1, 'UNUSED', 0);" 2>/dev/null \
      || echo "could not grant $svc to $client"
  done
done
for _ in $(seq 10); do nc -z 127.0.0.1 22 2>/dev/null && { echo "sshd listens on 22"; exit 0; }; sleep 1; done
echo "sshd is not listening on 22"; exit 1

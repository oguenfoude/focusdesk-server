#!/usr/bin/env bash
set -Eeuo pipefail
VERSION=${VERSION:-1.1.16}
DEST=${DEST:-/opt/focusdesk-server}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
curl -fL -o "$TMP/server.zip" "https://github.com/rustdesk/rustdesk-server/releases/download/${VERSION}/rustdesk-server-linux-amd64.zip"
unzip -q -o "$TMP/server.zip" -d "$TMP/src"
sudo install -d "$DEST" /etc/focusdesk-server
sudo install -m 0755 "$TMP/src"/amd64/* "$DEST"/
if [ ! -f /etc/focusdesk-server/id_ed25519 ]; then
  ( cd /etc/focusdesk-server && sudo "$DEST/rustdesk-utils" genkeypair | sudo tee keys.txt >/dev/null )
fi
sudo install -m 0644 focusdesk-server.service focusdesk-relay.service /etc/systemd/system/
sudo systemctl daemon-reload
echo "Public key: $(sudo grep 'Public Key' /etc/focusdesk-server/keys.txt | sed 's/.*: *//')"

#!/usr/bin/env bash
set -Eeuo pipefail
[ -n "${1:-}" ] || { echo "usage: $0 <public-key>"; exit 2; }
exec /opt/focusdesk-server/rustdesk-utils doctor "$1"

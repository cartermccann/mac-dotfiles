#!/bin/bash
# Render config from template + secrets, then exec cliproxyapi. Used by the LaunchAgent.
set -euo pipefail
ENV="$HOME/.config/credentials/cliproxyapi.env"
CFG="$HOME/.config/cliproxyapi/config.yaml"
set -a; . "$ENV"; set +a
: "${CLIPROXY_API_KEY:?missing in $ENV}" "${MANAGEMENT_PASSWORD:?missing in $ENV}"
umask 077
mkdir -p "$(dirname "$CFG")" "$HOME/.cli-proxy-api"
sed -e "s|@CLIPROXY_API_KEY@|$CLIPROXY_API_KEY|" -e "s|@HOME@|$HOME|" \
  "$(dirname "$0")/config.yaml.tmpl" > "$CFG.tmp"
mv -f "$CFG.tmp" "$CFG"
exec /opt/homebrew/bin/cliproxyapi -config "$CFG"

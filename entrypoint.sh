#!/bin/sh
set -e

# === Generate cli-proxy-api config.yaml ===
cat > /CLIProxyAPI/config.yaml << EOF2
host: "${HOST:-}"
port: ${PORT:-8317}
remote-management:
  allow-remote: true
  secret-key: "${MANAGEMENT_PASSWORD:-}"
auth-dir: "~/.cli-proxy-api"
debug: ${DEBUG:-false}
EOF2

echo "[entrypoint] config.yaml written (port=${PORT:-8317}, debug=${DEBUG:-false})"

# === Start Cloudflare Tunnel in background (if token provided) ===
if [ -n "$TUNNEL_TOKEN" ]; then
  echo "[entrypoint] starting cloudflared tunnel..."
  cloudflared tunnel --no-autoupdate --protocol http2 run --token "$TUNNEL_TOKEN" &
else
  echo "[entrypoint] TUNNEL_TOKEN not set, skipping cloudflared"
fi

# === Run cli-proxy-api in foreground (keeps container alive) ===
echo "[entrypoint] starting cli-proxy-api..."
exec /CLIProxyAPI/CLIProxyAPI -config /CLIProxyAPI/config.yaml

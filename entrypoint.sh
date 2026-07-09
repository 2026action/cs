#!/bin/sh
set -e

# === Generate cli-proxy-api config.yaml ===
cat > /CLIProxyAPI/config.yaml << EOF
host: "${HOST:-}"
port: ${PORT:-8317}
remote-management:
  allow-remote: true
  secret-key: "${MANAGEMENT_PASSWORD:-}"
auth-dir: "~/.cli-proxy-api"
debug: ${DEBUG:-false}
EOF

# === Start cli-proxy-api in background ===
/CLIProxyAPI/CLIProxyAPI -config /CLIProxyAPI/config.yaml &
CLIPROXY_PID=$!
echo "[entrypoint] cli-proxy-api started (PID: $CLIPROXY_PID)"

# === Trap SIGTERM/SIGINT to clean up ===
cleanup() {
    echo "[entrypoint] shutting down..."
    kill $CLIPROXY_PID 2>/dev/null || true
    exit 0
}
trap cleanup TERM INT

# === Start cloudflared tunnel (foreground, keeps container alive) ===
echo "[entrypoint] starting cloudflared tunnel..."
exec cloudflared tunnel --no-autoupdate run --token "${TUNNEL_TOKEN}"
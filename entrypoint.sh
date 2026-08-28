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

echo "[entrypoint] config.yaml written (port=${PORT:-8317}, debug=${DEBUG:-false})"

# === Run cli-proxy-api in foreground (keeps container alive) ===
echo "[entrypoint] starting cli-proxy-api..."
exec /CLIProxyAPI/CLIProxyAPI -config /CLIProxyAPI/config.yaml
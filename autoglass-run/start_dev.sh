#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FRONT="$ROOT/frontend"
BACK="$ROOT/backend/Autoglass.Orders.Api"

API_PORT="${API_PORT:-8080}"
FRONT_PORT="${FRONT_PORT:-4200}"

echo "== DEV MODE =="
echo "API:   http://localhost:${API_PORT}"
echo "Front: http://localhost:${FRONT_PORT}"

PROXY="$FRONT/proxy.conf.json"
if [[ ! -f "$PROXY" ]]; then
cat > "$PROXY" <<JSON
{
  "/api": {
    "target": "http://localhost:${API_PORT}",
    "secure": false,
    "changeOrigin": true
  }
}
JSON
fi

"$ROOT/autoglass-run/kill_port.sh" "${API_PORT}" || true
"$ROOT/autoglass-run/kill_port.sh" "${FRONT_PORT}" || true

echo
echo ">> Em um terminal rode:"
echo "cd \"$BACK\" && dotnet watch run --urls http://localhost:${API_PORT}"
echo
echo ">> Em outro terminal rode:"
echo "cd \"$FRONT\" && ng serve --port ${FRONT_PORT} --proxy-config proxy.conf.json"

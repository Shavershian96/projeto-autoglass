#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FRONT="$ROOT/frontend"
BACK="$ROOT/backend/Autoglass.Orders.Api"
WWW="$BACK/wwwroot"
PORT="${PORT:-8080}"
URLS="http://localhost:${PORT}"

cd "$FRONT"
npm ci || npm i
ng build --configuration production --output-path "$WWW"

"$ROOT/autoglass-run/kill_port.sh" "${PORT}"

cd "$BACK"
dotnet run --urls "${URLS}"

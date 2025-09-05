#!/usr/bin/env bash
set -euo pipefail

# Para processos na porta 8080 (API .NET), 4200 (Angular) e 5900+ (Lazarus se rodar com VNC)
for port in 8080 4200; do
  if command -v fuser >/dev/null; then
    fuser -k "${port}"/tcp 2>/dev/null || true
  elif command -v lsof >/dev/null; then
    lsof -ti :"${port}" | xargs -r kill -9
  fi
done

echo "✅ Serviços (API/Angular) parados."

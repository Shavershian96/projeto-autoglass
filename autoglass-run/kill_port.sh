#!/usr/bin/env bash
set -euo pipefail
PORT="${1:-8080}"
echo ">> Verificando processos na porta :$PORT"
PIDS=$(ss -ltnp | awk -v p=":$PORT" '$4 ~ p {print $7}' | sed -E 's/.*pid=([0-9]+).*/\1/' | sort -u || true)
if [[ -z "${PIDS}" ]]; then
  echo ">> Nenhum processo na porta ${PORT}."
  exit 0
fi
for pid in ${PIDS}; do
  kill "${pid}" 2>/dev/null || true
  sleep 1
  kill -9 "${pid}" 2>/dev/null || true
done
echo ">> Porta ${PORT} liberada."

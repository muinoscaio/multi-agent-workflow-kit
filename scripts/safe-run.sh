#!/usr/bin/env bash
# safe-run.sh — Executa comandos pesados (builds, testes, renders) em fila (flock)
# dentro de um escopo systemd temporário com teto rígido de RAM, swap=0 e reserva no host.
#
# Uso:
#   ./scripts/safe-run.sh run <MEMORY_MB> <TIMEOUT> <COMANDO...>
#
# Exemplo:
#   ./scripts/safe-run.sh run 2048 300s npm run build
#   SAFE_RUN_RESERVE_MB=1536 ./scripts/safe-run.sh run 1536 300s pytest -q

set -euo pipefail

LOCK_FILE="${SAFE_RUN_LOCK:-/tmp/multi-agent-heavy.lock}"
RESERVE_MB="${SAFE_RUN_RESERVE_MB:-1536}"

usage() {
  echo "Uso: $0 run <MEMORY_MB> <TIMEOUT> <COMANDO...>" >&2
  echo "Exemplo: $0 run 2048 300s npm run build" >&2
  exit 2
}

[[ "${1:-}" == "run" && $# -ge 4 ]] || usage
shift

MEM_MB="$1"
DEADLINE="$2"
shift 2

if ! [[ "$MEM_MB" =~ ^[0-9]+$ ]] || (( MEM_MB < 128 )); then
  echo "Erro: MEMORY_MB inválido ('$MEM_MB'). Use um inteiro >= 128." >&2
  exit 2
fi

if ! command -v flock >/dev/null 2>&1; then
  echo "Erro: 'flock' não encontrado no PATH." >&2
  exit 127
fi

if ! command -v systemd-run >/dev/null 2>&1; then
  echo "Erro: 'systemd-run' não encontrado no PATH." >&2
  exit 127
fi

exec flock --close "$LOCK_FILE" \
  systemd-run --user --scope --quiet --collect \
    -p "MemoryMax=${MEM_MB}M" \
    -p "MemorySwapMax=0" \
    -- /usr/bin/env bash -c '
      set -euo pipefail
      mb="$1"
      reserve="$2"
      deadline="$3"
      shift 3

      avail_kib=$(awk "/^MemAvailable:/ {print \$2}" /proc/meminfo)
      req_kib=$(( (mb + reserve) * 1024 ))

      if (( avail_kib < req_kib )); then
        echo "[safe-run] MemAvailable insuficiente: $((avail_kib / 1024)) MiB livres; necessário >= $((mb + reserve)) MiB (scope=${mb} MiB + reserva=${reserve} MiB)." >&2
        exit 75
      fi

      echo "[safe-run] scope=${mb}MiB swap=0 avail=$((avail_kib / 1024))MiB timeout=${deadline} cmd=$*" >&2
      timeout --kill-after=15s "$deadline" "$@"
    ' guard "$MEM_MB" "$RESERVE_MB" "$DEADLINE" "$@"

#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/.codex/notify_hook.log"

{
  echo "[$(date -Is)] pwd=$PWD argv_count=$# ssh_connection=${SSH_CONNECTION:-} ssh_client=${SSH_CLIENT:-} term=${TERM:-} platform=${PLATFORM:-}"
  i=1
  for a in "$@"; do
    echo "  arg${i}=$a"
    i=$((i + 1))
  done
} >> "$LOG"

# Some IDE/app-server launches do not propagate SSH_* env vars.
# Force SSH relay mode so peon always routes audio to localhost:19998.
export PLATFORM=ssh
export PEON_RELAY_HOST=localhost
export PEON_RELAY_PORT=19998

exec bash "$HOME/.claude/hooks/peon-ping/adapters/codex.sh" "$@"

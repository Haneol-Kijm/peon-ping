#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/.codex/notify_hook.log"
CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
RELAY_ENV="$CODEX_HOME_DIR/peon-relay.env"

{
  echo "[$(date -Is)] pwd=$PWD argv_count=$# ssh_connection=${SSH_CONNECTION:-} ssh_client=${SSH_CLIENT:-} term=${TERM:-} platform=${PLATFORM:-}"
  i=1
  for a in "$@"; do
    echo "  arg${i}=$a"
    i=$((i + 1))
  done
} >> "$LOG"

if [ -f "$RELAY_ENV" ]; then
  # shellcheck disable=SC1090
  . "$RELAY_ENV"
fi

# Some IDE/app-server launches do not propagate SSH_* env vars.
# Force SSH relay mode. Relay target can be pinned in ~/.codex/peon-relay.env;
# otherwise peon.sh falls back to its default SSH target (localhost:19998).
export PLATFORM=ssh
if [ -n "${PEON_RELAY_HOST:-}" ]; then
  export PEON_RELAY_HOST
fi
export PEON_RELAY_PORT="${PEON_RELAY_PORT:-19998}"

exec bash "$HOME/.claude/hooks/peon-ping/adapters/codex.sh" "$@"

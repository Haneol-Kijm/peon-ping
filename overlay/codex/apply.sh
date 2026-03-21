#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_WRAPPER="$SCRIPT_DIR/codex_notify_wrapper.sh"
PEON_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/hooks/peon-ping"
TARGET_DIR="$PEON_DIR/adapters"
TARGET_WRAPPER="$TARGET_DIR/codex_notify_wrapper.sh"
CODEX_HOME_DIR="${CODEX_HOME:-$HOME/.codex}"
CODEX_CONFIG="$CODEX_HOME_DIR/config.toml"
CODEX_RELAY_ENV="$CODEX_HOME_DIR/peon-relay.env"
EXPECTED_NOTIFY="notify = [\"bash\", \"$TARGET_WRAPPER\"]"

if [ ! -f "$SOURCE_WRAPPER" ]; then
  echo "Missing source wrapper: $SOURCE_WRAPPER" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
cp "$SOURCE_WRAPPER" "$TARGET_WRAPPER"
chmod +x "$TARGET_WRAPPER"

echo "Installed Codex wrapper:"
echo "  $TARGET_WRAPPER"
echo
echo "Optional relay override file:"
echo "  $CODEX_RELAY_ENV"
if [ -f "$CODEX_RELAY_ENV" ]; then
  echo "Detected relay override file."
else
  echo "Create it if Codex notify should use a non-local relay host."
fi

if [ ! -f "$CODEX_CONFIG" ]; then
  echo
  echo "Codex config not found:"
  echo "  $CODEX_CONFIG"
  echo
  echo "Add this line manually:"
  echo "  $EXPECTED_NOTIFY"
  exit 0
fi

if grep -Fqx "$EXPECTED_NOTIFY" "$CODEX_CONFIG"; then
  echo
  echo "Codex notify entry already matches expected wrapper."
  exit 0
fi

echo
echo "Codex config exists but notify entry does not match expected wrapper."
echo "Expected:"
echo "  $EXPECTED_NOTIFY"
echo
echo "Current notify lines:"
grep -n '^notify = ' "$CODEX_CONFIG" || true
echo
echo "Update $CODEX_CONFIG manually."

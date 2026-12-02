#!/usr/bin/env bash
set -euo pipefail

PORT="${SERVER_PORT:-7777}"
EXE="${SERVER_EXECUTABLE:-/opt/server/SavitriServer.x86_64}"

if [[ ! -x "$EXE" ]]; then
  echo "Server executable not found or not executable: $EXE" >&2
  exit 1
fi

if [[ -n "${SECRET_KEY:-}" ]]; then
  echo "Starting playit.gg UDP agent for localhost:${PORT}"
  /usr/local/bin/playit --secret "$SECRET_KEY" --platform-docker &
else
  echo "SECRET_KEY is not set - playit.gg tunnel disabled."
fi

echo "Starting Unity dedicated server on UDP port ${PORT}"
exec "$EXE" -batchmode -nographics -logFile /dev/stdout -port "$PORT" "$@"

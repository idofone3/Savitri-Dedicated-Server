#!/usr/bin/env bash
set -euo pipefail

PORT="${SERVER_PORT:-7777}"
EXE="${SERVER_EXECUTABLE:-/opt/server/SavitriServer.x86_64}"
ARTIFACT="${SERVER_ARTIFACT_URL:-https://github.com/idofone3/Savitri/releases/download/server-latest/server-linux.tar.gz}"

echo "Fetching latest server artifact from game repo..."
curl -fsSL -o /tmp/server-linux.tar.gz "$ARTIFACT"
tar -xzf /tmp/server-linux.tar.gz -C /opt/server
chmod +x "$EXE"
rm -f /tmp/server-linux.tar.gz

if [[ -n "${SECRET_KEY:-}" ]]; then
  echo "Starting playit.gg UDP agent for localhost:${PORT}"
  /usr/local/bin/playit --secret "$SECRET_KEY" --platform-docker &
else
  echo "SECRET_KEY is not set - playit.gg tunnel disabled."
fi

echo "Starting Unity dedicated server on UDP port ${PORT}"
exec "$EXE" -batchmode -nographics -logFile /dev/stdout -port "$PORT" "$@"

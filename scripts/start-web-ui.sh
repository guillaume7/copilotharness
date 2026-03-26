#!/usr/bin/env bash
set -euo pipefail

WEB_UI_HOST="${WEB_UI_HOST:-0.0.0.0}"
WEB_UI_PORT="${WEB_UI_PORT:-3000}"

TTYD_ARGS=(
  "-i" "${WEB_UI_HOST}"
  "-p" "${WEB_UI_PORT}"
  "-O"
  "-W"
  "-t" "titleFixed=CopilotStation"
)

if [[ -n "${WEB_USERNAME:-}" && -n "${WEB_PASSWORD:-}" ]]; then
  TTYD_ARGS+=("-c" "${WEB_USERNAME}:${WEB_PASSWORD}")
fi

exec ttyd "${TTYD_ARGS[@]}" /usr/local/bin/copilot-shell.sh

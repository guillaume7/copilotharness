#!/usr/bin/env bash
set -euo pipefail

LIGHTPANDA_HOST="${LIGHTPANDA_HOST:-127.0.0.1}"
LIGHTPANDA_PORT="${LIGHTPANDA_PORT:-9222}"
LIGHTPANDA_LOG_LEVEL="${LIGHTPANDA_LOG_LEVEL:-info}"
LIGHTPANDA_EXTRA_ARGS="${LIGHTPANDA_EXTRA_ARGS:-}"

mkdir -p "${HOME}/.cache/lightpanda"

exec /usr/local/bin/lightpanda serve \
  --host "${LIGHTPANDA_HOST}" \
  --port "${LIGHTPANDA_PORT}" \
  --log-format pretty \
  --log-level "${LIGHTPANDA_LOG_LEVEL}" \
  ${LIGHTPANDA_EXTRA_ARGS}

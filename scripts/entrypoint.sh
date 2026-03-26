#!/usr/bin/env bash
set -euo pipefail

COPILOT_USER="${COPILOT_USER:-copilot}"
COPILOT_GROUP="${COPILOT_GROUP:-copilot}"
COPILOT_HOME="${COPILOT_HOME:-/home/copilot}"
WORKSPACE="${WORKSPACE:-/workspace}"
PUID="${PUID:-1000}"
PGID="${PGID:-1000}"
CHOWN_WORKSPACE="${CHOWN_WORKSPACE:-false}"

CURRENT_UID="$(id -u "${COPILOT_USER}")"
CURRENT_GID="$(id -g "${COPILOT_USER}")"

if [[ "${PGID}" != "${CURRENT_GID}" ]]; then
  groupmod -o -g "${PGID}" "${COPILOT_GROUP}"
fi

if [[ "${PUID}" != "${CURRENT_UID}" ]]; then
  usermod -o -u "${PUID}" "${COPILOT_USER}"
fi

mkdir -p "${COPILOT_HOME}" "${WORKSPACE}"
chown -R "${PUID}:${PGID}" "${COPILOT_HOME}"

if [[ "${CHOWN_WORKSPACE}" == "true" ]]; then
  chown -R "${PUID}:${PGID}" "${WORKSPACE}"
fi

/usr/local/bin/bootstrap.sh

cleanup() {
  if [[ -n "${WEB_UI_PID:-}" ]]; then
    kill "${WEB_UI_PID}" 2>/dev/null || true
  fi
  if [[ -n "${LIGHTPANDA_PID:-}" ]]; then
    kill "${LIGHTPANDA_PID}" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

sudo -E -H -u "${COPILOT_USER}" /usr/local/bin/start-lightpanda.sh &
LIGHTPANDA_PID=$!

if [[ $# -gt 0 ]]; then
  sudo -E -H -u "${COPILOT_USER}" "$@" &
else
  sudo -E -H -u "${COPILOT_USER}" /usr/local/bin/start-web-ui.sh &
fi
WEB_UI_PID=$!

wait "${WEB_UI_PID}"

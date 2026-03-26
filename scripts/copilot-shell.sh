#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
export PATH="${HOME}/.local/bin:${PATH}"
export NVM_DIR="${HOME}/.nvm"

if [[ -s "${NVM_DIR}/nvm.sh" ]]; then
  # shellcheck disable=SC1090
  . "${NVM_DIR}/nvm.sh"
fi

mkdir -p "${WORKSPACE}"
cd "${WORKSPACE}"

exec bash --login

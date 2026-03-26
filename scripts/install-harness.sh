#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="${WORKSPACE:-/workspace}"
SOURCE_ROOT="${HARNESS_SOURCE_DIR:-/usr/local/share/copilot-station/harness/.github}"
TARGET_ROOT="${WORKSPACE}/.github"
FORCE=false

usage() {
  cat <<'EOF'
Usage: init-harness [--force]

Copy the baked Copilot Station harness into the current workspace.

By default, existing files are preserved.

Options:
  --force   overwrite existing harness files in the workspace
  --help    show this help text
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --force)
      FORCE=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ ! -d "${SOURCE_ROOT}" ]]; then
  echo "Harness source not found: ${SOURCE_ROOT}" >&2
  exit 1
fi

mkdir -p "${TARGET_ROOT}/agents" "${TARGET_ROOT}/skills" "${TARGET_ROOT}/prompts"

copy_tree() {
  local source_path="$1"
  local target_path="$2"

  if [[ ! -d "${source_path}" ]]; then
    return
  fi

  mkdir -p "${target_path}"

  if [[ "${FORCE}" == "true" ]]; then
    cp -a "${source_path}/." "${target_path}/"
  else
    cp -a -n "${source_path}/." "${target_path}/"
  fi
}

copy_file() {
  local source_path="$1"
  local target_path="$2"

  if [[ ! -f "${source_path}" ]]; then
    return
  fi

  mkdir -p "$(dirname "${target_path}")"

  if [[ "${FORCE}" == "true" || ! -f "${target_path}" ]]; then
    cp -a "${source_path}" "${target_path}"
  fi
}

copy_tree "${SOURCE_ROOT}/agents" "${TARGET_ROOT}/agents"
copy_tree "${SOURCE_ROOT}/skills" "${TARGET_ROOT}/skills"
copy_tree "${SOURCE_ROOT}/prompts" "${TARGET_ROOT}/prompts"
copy_file "${SOURCE_ROOT}/copilot-instructions.md" "${TARGET_ROOT}/copilot-instructions.md"

agents_count="$(find "${TARGET_ROOT}/agents" -maxdepth 1 -type f -name '*.agent.md' | wc -l | tr -d ' ')"
skills_count="$(find "${TARGET_ROOT}/skills" -mindepth 2 -maxdepth 2 -type f -name 'SKILL.md' | wc -l | tr -d ' ')"
prompts_count="$(find "${TARGET_ROOT}/prompts" -maxdepth 1 -type f -name '*.prompt.md' | wc -l | tr -d ' ')"

printf 'Initialized Copilot Station harness in %s\n' "${TARGET_ROOT}"
printf 'Installed %s agents, %s skills, and %s prompt files.\n' "${agents_count}" "${skills_count}" "${prompts_count}"
printf 'If Copilot is already running, use /skills reload and reopen /agent if needed.\n'

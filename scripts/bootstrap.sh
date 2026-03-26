#!/usr/bin/env bash
set -euo pipefail

COPILOT_HOME="${COPILOT_HOME:-/home/copilot}"
COPILOT_USER="${COPILOT_USER:-copilot}"
COPILOT_GROUP="${COPILOT_GROUP:-copilot}"
WORKSPACE="${WORKSPACE:-/workspace}"
SOURCE_DIR="/usr/local/share/copilot-station/config"
HARNESS_SOURCE_DIR="/usr/local/share/copilot-station/harness/.github"
COPILOT_DIR="${COPILOT_HOME}/.copilot"
MEMORY_DIR="${COPILOT_DIR}/memory"
SENTINEL="${COPILOT_DIR}/.bootstrapped"
WORKSPACE_GITHUB_DIR="${WORKSPACE}/.github"
WORKSPACE_PROMPTS_DIR="${WORKSPACE_GITHUB_DIR}/prompts"
WORKSPACE_INIT_SKILL_DIR="${WORKSPACE_GITHUB_DIR}/skills/init-harness"

mkdir -p "${COPILOT_DIR}" "${MEMORY_DIR}" "${COPILOT_HOME}/.cache/playwright-mcp"

if [[ ! -f "${COPILOT_DIR}/mcp-config.json" ]]; then
  cp "${SOURCE_DIR}/copilot/mcp-config.json" "${COPILOT_DIR}/mcp-config.json"
fi

if [[ ! -f "${MEMORY_DIR}/AGENT_MEMORY.md" ]]; then
  cp "${SOURCE_DIR}/memory/AGENT_MEMORY.md" "${MEMORY_DIR}/AGENT_MEMORY.md"
fi

if [[ ! -f "${MEMORY_DIR}/state.json" ]]; then
  cp "${SOURCE_DIR}/memory/state.json" "${MEMORY_DIR}/state.json"
fi

if [[ ! -f "${MEMORY_DIR}/graph-memory.json" ]]; then
  cp "${SOURCE_DIR}/memory/graph-memory.json" "${MEMORY_DIR}/graph-memory.json"
fi

mkdir -p "${WORKSPACE}/.agent-memory"
mkdir -p "${WORKSPACE_PROMPTS_DIR}" "${WORKSPACE_INIT_SKILL_DIR}"

if [[ ! -f "${WORKSPACE}/.agent-memory/README.md" ]]; then
  cp "${SOURCE_DIR}/memory/AGENT_MEMORY.md" "${WORKSPACE}/.agent-memory/README.md"
fi

if [[ ! -f "${WORKSPACE}/.agent-memory/state.json" ]]; then
  cp "${SOURCE_DIR}/memory/state.json" "${WORKSPACE}/.agent-memory/state.json"
fi

if [[ -f "${HARNESS_SOURCE_DIR}/prompts/init-harness.prompt.md" && ! -f "${WORKSPACE_PROMPTS_DIR}/init-harness.prompt.md" ]]; then
  cp "${HARNESS_SOURCE_DIR}/prompts/init-harness.prompt.md" "${WORKSPACE_PROMPTS_DIR}/init-harness.prompt.md"
fi

if [[ -f "${HARNESS_SOURCE_DIR}/skills/init-harness/SKILL.md" && ! -f "${WORKSPACE_INIT_SKILL_DIR}/SKILL.md" ]]; then
  cp "${HARNESS_SOURCE_DIR}/skills/init-harness/SKILL.md" "${WORKSPACE_INIT_SKILL_DIR}/SKILL.md"
fi

touch "${SENTINEL}"

chown -R "${COPILOT_USER}:${COPILOT_GROUP}" "${COPILOT_DIR}" "${COPILOT_HOME}/.cache"
chown -R "${COPILOT_USER}:${COPILOT_GROUP}" "${WORKSPACE}/.agent-memory"
chown -R "${COPILOT_USER}:${COPILOT_GROUP}" "${WORKSPACE_PROMPTS_DIR}" "${WORKSPACE_INIT_SKILL_DIR}"

GIT_USER_NAME="${GIT_USER_NAME:-Copilot User}"
GIT_USER_EMAIL="${GIT_USER_EMAIL:-copilot@example.invalid}"

runuser -u "${COPILOT_USER}" -- env HOME="${COPILOT_HOME}" git config --global safe.directory "${WORKSPACE}"
runuser -u "${COPILOT_USER}" -- env HOME="${COPILOT_HOME}" git config --global user.name "${GIT_USER_NAME}"
runuser -u "${COPILOT_USER}" -- env HOME="${COPILOT_HOME}" git config --global user.email "${GIT_USER_EMAIL}"

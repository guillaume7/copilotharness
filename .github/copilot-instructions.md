# Copilot instructions for this repository

## Build, validation, and targeted checks

This repository is a Dockerized workstation image, so the main build/test surface is the container image and its runtime scripts.

### Build the image

```bash
docker build -t copilot-station:test .
```

### Start the full local stack

```bash
mkdir -p workspace
docker compose up -d --build
```

### Validate the Compose file

```bash
docker compose config
```

### Shell-script syntax check

```bash
bash -n scripts/*.sh
```

### Targeted single-check commands

Use these instead of always re-running the whole stack:

```bash
# Check one CLI binary
docker run --rm --entrypoint /bin/sh copilot-station:test -lc 'gh --version | head -n 1'

# Check Copilot CLI is on PATH
docker run --rm --entrypoint /bin/sh copilot-station:test -lc 'copilot --version'

# Check the web UI responds
docker run -d --name copilot-station-smoke -p 13000:3000 -p 19222:9222 copilot-station:test
curl -I --http1.1 http://127.0.0.1:13000/
docker rm -f copilot-station-smoke

# Check Lightpanda's published CDP port is reachable
docker run -d --name copilot-station-smoke -p 13000:3000 -p 19222:9222 copilot-station:test
timeout 5 bash -lc 'exec 3<>/dev/tcp/127.0.0.1/19222'
docker rm -f copilot-station-smoke
```

There is no conventional unit-test suite yet; targeted smoke checks are the primary validation path.

## Core mental model

Use this vocabulary consistently when reasoning about the repo:

- **Git worktrees** = parallel execution environments. If parallel agent work is introduced later, prefer separate worktrees over mixing concurrent edits in one workspace.
- **Karpathy loop** = the core reasoning loop. In this repo, that usually means: inspect Docker/runtime config, change one layer, rebuild, then run a narrow smoke check.
- **Harness** = the orchestrator around the agent. Here that means the container image, entrypoint, web shell, MCP wiring, and runtime process model.
- **Memory (L1-L3)** = the persistent learning surface:
  - **L1**: local markdown memory in `/workspace/.agent-memory/`
  - **L2**: user-level JSON/config memory in `/home/copilot/.copilot/`
  - **L3**: optional graph memory through the Neo4j sidecar/profile
- **Validation** = correctness gate. For this repo, correctness is primarily Docker build success plus targeted runtime smoke checks.

The intended self-improvement flow is:

1. **Task**
2. **Agent executes** via the **Karpathy loop**
3. **Evaluator agent** scores the result
4. **Reflection agent** analyzes mistakes or weak spots
5. **Memory updated (L3)** with durable lessons/patterns
6. **Next task is better**

The intended fleet model is also phase-based:

1. **Interactive vision of product**
2. **Product planning**
   - architecture + ADRs
   - themes, epics, and BDD user stories
3. **Autopilot build**

## High-level architecture

This repository builds a Copilot-first AI workstation image rather than an application server.

- The whole repo is the **harness** for a Copilot-first workstation rather than an app codebase.
- `Dockerfile` is the product definition. It uses a multi-stage build:
  - a Go builder stage compiles `github-mcp-server`
  - the runtime stage is `node:22-bookworm-slim` and installs the browser/runtime/tooling stack
- `docker-compose.yaml` defines the main workstation service and an optional `memory-graph` Neo4j sidecar under the `graph-memory` profile.
- `scripts/entrypoint.sh` is the runtime orchestrator:
  - remaps UID/GID from `PUID` / `PGID`
  - optionally fixes workspace ownership
  - runs first-boot seeding via `bootstrap.sh`
  - starts Lightpanda and the web UI, or a custom command if one is passed
- `scripts/bootstrap.sh` seeds persistent user configuration into `/home/copilot/.copilot/` and workspace memory into `/workspace/.agent-memory/`. It only copies missing files, so user edits survive rebuilds/restarts.
- `scripts/start-web-ui.sh` runs `ttyd`, which serves a browser terminal on port `3000`.
- `scripts/copilot-shell.sh` is the shell that `ttyd` launches. It loads `nvm`, extends `PATH`, and always drops the session into `/workspace`.
- `scripts/start-lightpanda.sh` starts Lightpanda on port `9222`.
- `config/copilot/mcp-config.json` wires the local MCP servers:
  - `github-mcp-server` runs as a local stdio server and reads `GITHUB_PERSONAL_ACCESS_TOKEN`
  - `playwright-mcp` runs locally and connects to Lightpanda over CDP at `ws://127.0.0.1:9222`
- `config/memory/` defines the seeded **memory** model:
  - markdown memory (`AGENT_MEMORY.md`) for L1-style durable notes
  - JSON state/config (`state.json`, `graph-memory.json`) for L2-style machine-readable state
  - optional graph memory via Neo4j sidecar for L3-style relationship memory

## Available custom agents

This repository now includes repo-level custom agents in `.github/agents/`:

- `default-orchestrator`
- `product-vision-interviewer`
- `ux-synthesizer`
- `system-architect`
- `bdd-planner`
- `build-captain`
- `frontend-implementer`
- `backend-implementer`
- `evaluator-agent`
- `reflection-agent`
- `self-healing-agent`

Use `/agent` in the CLI to browse them, or reference them directly in prompts.

Start with `default-orchestrator` when you want one entrypoint that decides which phase, agent, and skill should be used next.

## Available project skills

This repository now includes repo-level skills in `.github/skills/`:

- `init-harness`
- `karpathy-loop`
- `worktree-fleet-orchestration`
- `product-vision-discovery`
- `architecture-adr`
- `themes-epics-bdd`
- `vertical-slice-delivery`
- `frontend-ux-validation`
- `backend-contract-validation`
- `evaluator-scorecard`
- `reflection-memory-writeback`
- `self-healing-debugging`

Use `/skills list` to inspect them and `/skills reload` if you add or change one during a session.

The attached workspace is also seeded with:

- `.github/skills/init-harness/SKILL.md`
- `.github/prompts/init-harness.prompt.md`

Use the shell command `init-harness` to copy the full Copilot Station harness into the attached workspace without overwriting existing files. Use `init-harness --force` to refresh it.

The intended fleet remains:

- **Default entrypoint**: `default-orchestrator`
- **Vision phase**: `product-vision-interviewer`, `ux-synthesizer`
- **Planning phase**: `system-architect`, `bdd-planner`
- **Autopilot build phase**: `build-captain`, `frontend-implementer`, `backend-implementer`, `evaluator-agent`, `reflection-agent`, `self-healing-agent`

## Key conventions

- Treat this repo as an image/runtime repo, not a normal app repo. Most changes belong in `Dockerfile`, `scripts/`, `config/`, or `docker-compose.yaml`, not in application source directories.
- Default to a **Karpathy loop** workflow: inspect one layer, edit surgically, rebuild, run the smallest validation that proves the change, then widen validation only if needed.
- When parallel work is needed, prefer separate **git worktrees** over shared edits in one checkout.
- The default runtime user is `copilot`, created by renaming the base image's `node` user. Preserve that pattern if you touch user setup.
- `/workspace` is the canonical working directory. If you change workspace paths, update `Dockerfile`, `docker-compose.yaml`, `entrypoint.sh`, `copilot-shell.sh`, `bootstrap.sh`, and `README.md` together.
- Bootstrap is intentionally idempotent and non-destructive:
  - seed files only when missing
  - preserve user-modified files in `/home/copilot/.copilot/` and `/workspace/.agent-memory/`
- The web UI is intentionally lightweight:
  - `ttyd` is the browser access layer
  - it launches `/usr/local/bin/copilot-shell.sh`, not `copilot` directly
  - shell login behavior matters because `nvm` is sourced there
- Lightpanda is the default browser runtime. Playwright is configured to connect to it over CDP; avoid introducing Chromium/Xvfb-style assumptions unless the architecture is deliberately changing.
- Local MCP configuration is part of the product:
  - keep GitHub auth environment-driven
  - do not hardcode tokens
  - if you change MCP command paths or ports, update both runtime config and README/docs
- **Memory** is tiered by design:
  - workspace markdown memory should stay lightweight and human-readable
  - user config/state in `~/.copilot/` should stay bootstrap-safe and machine-readable
  - graph memory should remain optional unless the architecture is explicitly being upgraded
- When adding future evaluator/reflection flows, write short reusable findings into the appropriate memory tier instead of burying them only in ad hoc logs.
- Prefer building **skills** as small tool-centric loops that agents can compose:
  - harness skills
  - product/UX skills
  - planning skills
  - build skills
  - self-improvement/self-healing skills
- **Validation** is part of the architecture, not a cleanup step. Changes to the harness, memory model, or runtime scripts should ship with the smallest convincing smoke check.

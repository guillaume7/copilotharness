# Copilot Station

Lean Docker workstation for `copilot`, local MCPs, and Lightpanda.

## Product shape

This image is organized around three axes:

1. **Agent harness**
   - GitHub Copilot CLI
   - `gh`
   - lightweight browser access via `ttyd`
   - local GitHub MCP + Playwright MCP
   - Lightpanda as the headless browser runtime
   - Node/npm/nvm, TypeScript/React tooling, Go, PostgreSQL client/dev libraries

2. **Agent memory**
   - seeded markdown memory
   - seeded JSON config/state
   - optional graph-memory sidecar via Neo4j Compose profile

3. **Self-improvement loop**
   - smoke-testable startup shape
   - explicit config templates
   - simple process model with inspectable scripts

The intended feedback loop is:

1. **Task**
2. **Agent executes** via the Karpathy loop
3. **Evaluator agent** scores the result
4. **Reflection agent** analyzes mistakes
5. **Memory updated (L3)**
6. **Next task is better**

## Fleet operating model

This harness is meant to ride a **fleet of agents** rather than a single monolithic assistant. The goal is to make product work parallel, composable, and self-improving across UX, frontend, and backend delivery.

### Core concepts

- **Git worktrees** = parallel execution environments for multiple active agents
- **Karpathy loop** = inspect -> change -> validate -> reflect
- **Harness** = container image + runtime scripts + web shell + MCPs + browser/runtime tooling
- **Memory**
  - **L1** = local markdown memory in the workspace
  - **L2** = user/config JSON memory in `~/.copilot/`
  - **L3** = durable cross-task memory, optionally backed by graph memory
- **Validation** = evaluator-grade correctness gate, not an afterthought

## Three delivery phases

### 1. Interactive vision of product

This phase should stay conversational and exploratory. The goal is to shape the product before implementation pressure narrows the solution too early.

Recommended agents:

- **Vision interviewer** — turns vague ideas into product intent, constraints, and success criteria
- **UX synthesizer** — converts raw vision into user journeys, information architecture, and interface concepts
- **Market/product researcher** — gathers product references, competitor patterns, and positioning inputs
- **Prototype storyteller** — turns the emerging concept into demoable flows and narrative walkthroughs

Recommended skill packs:

- stakeholder interview synthesis
- JTBD / problem framing
- persona and user-journey drafting
- UX flow mapping
- IA and navigation modeling
- product narrative / demo-script writing

### 2. Product planning

This phase should convert vision into executable plans that are still product-oriented, not just task lists.

#### 2.1 Architecture + ADRs

Recommended agents:

- **System architect** — proposes system boundaries, services, and deployment shape
- **Frontend architect** — defines UX shell, state model, routing, and design-system direction
- **Backend architect** — defines APIs, data ownership, async flows, and persistence boundaries
- **ADR writer** — turns architectural choices into durable records with trade-offs

Recommended skill packs:

- bounded-context mapping
- API contract design
- schema and migration planning
- event/workflow design
- deployment topology design
- ADR drafting and revision

#### 2.2 Themes, epics, and BDD user stories

Recommended agents:

- **Product planner** — organizes roadmap into themes and epics
- **Story slicer** — breaks epics into thin vertical slices
- **BDD writer** — turns slices into behavior-driven user stories and acceptance criteria
- **Delivery planner** — sequences slices into an execution order that supports validation and learning

Recommended skill packs:

- theme and epic decomposition
- story slicing by user value
- Given/When/Then authoring
- acceptance-test drafting
- dependency and risk mapping
- roadmap sequencing

### 3. Autopilot build

This phase should use a coordinated fleet, not one long-running coder, so the harness can scale product delivery across UX, frontend, backend, and quality loops.

Recommended agents:

- **Build captain** — orchestrates the fleet, worktree strategy, and merge order
- **Frontend implementer** — ships UI slices, design-system work, and interaction details
- **Backend implementer** — ships APIs, services, data flows, and integrations
- **UX polisher** — checks interaction quality, copy, navigation, and coherence
- **Evaluator agent** — scores output against acceptance criteria, architecture, and regressions
- **Reflection agent** — turns failures and inefficiencies into reusable heuristics
- **Self-healing agent** — repairs failing builds, flaky tests, drift, and broken contracts

Recommended skill packs:

- repo bootstrap and environment verification
- thin-slice implementation
- frontend loop (component -> behavior -> validation)
- backend loop (contract -> implementation -> validation)
- contract/regression checking
- bug triage and failure clustering
- flaky-test repair
- migration and rollback safety
- release hardening
- memory writeback to L1/L2/L3

## Composable modern skills

These skills should be designed as small, reusable capabilities that compose into larger loops.

### Harness skills

- build image
- launch stack
- open browser shell
- validate MCP wiring
- probe Lightpanda/CDP
- create isolated git worktree

### Product/UX skills

- clarify product vision
- generate UX flow
- turn vision into storyboard
- draft copy and empty states
- produce interaction checklist

### Planning skills

- draft ADR
- compare architecture options
- generate theme/epic map
- write BDD stories
- extract acceptance criteria

### Build skills

- implement vertical slice
- scaffold frontend feature
- scaffold backend feature
- write migration
- check API contract
- prepare release notes

### Self-improvement and self-healing skills

- score result against task
- detect regression surface
- reflect on failure
- convert reflection into memory
- retry with improved strategy
- heal broken environment
- stabilize flaky validation

## CLI-first skill/tool mapping

The skill system should make CLI tooling easy to reach instead of expecting the agent to rediscover tools from scratch each time.

- `copilot` — main interactive/product/build loop
- `gh` — issues, PRs, repo metadata, discussions, and release workflows
- `github-mcp-server` — GitHub context during planning, implementation, and review
- `playwright-mcp` + `lightpanda` — UX validation, browser automation, and self-healing checks
- `rg`, `fd`, `jq`, `git`, `tmux` — fast local reasoning and inspection tools
- `node`, `pnpm`, `typescript`, `go`, `psql` — language/runtime execution layer for product delivery

In practice, good skills should be thin wrappers around these tools plus memory and validation hooks.

## Copilot CLI out-of-the-box customization

This repository now ships with:

- custom agents in `.github/agents/`
- project skills in `.github/skills/`
- prompt files in `.github/prompts/`
- repository instructions in `.github/copilot-instructions.md`

Inside the web UI terminal, common entrypoints are:

```bash
copilot
```

Then inside the Copilot CLI session:

```text
/agent
/skills list
/skills reload
```

To install the harness into the attached `/workspace`, run:

```bash
init-harness
```

That copies the baked harness customizations into the current workspace:

- `.github/agents/`
- `.github/skills/`
- `.github/prompts/`
- `.github/copilot-instructions.md`

If you want to refresh existing harness files, use:

```bash
init-harness --force
```

Good starting prompts:

- `/init-harness`
- `Use the default-orchestrator agent as the main entrypoint and guide me from product vision to build.`
- `Use the product-vision-interviewer agent to help me shape a great product idea.`
- `Use the /themes-epics-bdd skill to turn this idea into themes, epics, and BDD stories.`
- `Use the build-captain agent to plan an autopilot build across frontend and backend slices.`

Recommended default flow:

1. Start with `default-orchestrator`
2. Let it route you to the right phase agent
3. Let specialized agents use the repo skills for ADRs, BDD slicing, delivery, evaluation, reflection, and self-healing

Note: GitHub Copilot CLI itself does not currently support repo-defined custom slash commands the same way editor chat surfaces do. In the CLI, use the shell command `init-harness` or ask Copilot to use the `init-harness` skill. In prompt-file-capable Copilot surfaces, `/init-harness` is also available.

## Quick start

```bash
mkdir -p workspace
docker compose up -d --build
```

Then open `http://localhost:3000`.

Inside the web terminal:

```bash
copilot
```

Use `/login` for Copilot auth.

For the local GitHub MCP server, set `GITHUB_PERSONAL_ACCESS_TOKEN` in your shell or `.env` before starting the container.

## Container publishing

This repository includes GitHub Actions workflow `.github/workflows/docker-publish.yaml`.

On pushes to `main`, it builds and publishes the image to:

- `ghcr.io/guillaume7/copilotharness:main`
- `ghcr.io/guillaume7/copilotharness:sha-<commit>`
- `ghcr.io/guillaume7/copilotharness:latest` on the default branch

On version tags like `v0.1.0`, it also publishes semver tags such as:

- `ghcr.io/guillaume7/copilotharness:v0.1.0`
- `ghcr.io/guillaume7/copilotharness:0.1`

## Optional graph memory

Start the optional Neo4j sidecar:

```bash
docker compose --profile graph-memory up -d
```

The seeded graph-memory config points at `bolt://memory-graph:7687`.

## Bundled tools

- `copilot`
- `gh`
- `github-mcp-server`
- `playwright-mcp`
- `lightpanda`
- `node`, `npm`, `nvm`
- `typescript`, `tsx`, `pnpm`, `vite`, `create-vite`, `esbuild`, `eslint`, `prettier`
- `go`
- `psql`, `libpq-dev`
- `git`, `rg`, `fd`, `fzf`, `bat`, `jq`, `tmux`, `tree`, `curl`, `wget`, `strace`, `lsof`

## Persistence

- Copilot config and memory live in the `copilot-home` Docker volume.
- Your code lives in `./workspace`.
- Bootstrap only seeds missing files, so local edits survive restarts.

## Notes

- Lightpanda runs automatically on port `9222`.
- Playwright MCP is configured to connect to the local Lightpanda CDP endpoint.
- Neo4j is optional to keep the default stack lighter on memory.

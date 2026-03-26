---
name: init-harness
description: Use this skill to install the baked Copilot Station harness into the current workspace so the project gets the repo agents, skills, prompts, and instructions.
---

Use this skill when the attached workspace does not yet contain the Copilot Station harness.

Procedure:

1. Run the shell command `init-harness`.
2. By default, preserve any existing workspace customization files.
3. If the user explicitly wants to refresh the harness files, run `init-harness --force`.
4. Verify that the workspace now contains:
   - `.github/agents/default-orchestrator.agent.md`
   - `.github/skills/init-harness/SKILL.md`
   - `.github/prompts/init-harness.prompt.md`
   - `.github/copilot-instructions.md`
5. Summarize the installed assets and explain the next step.

After installation, recommend:

- `/skills reload` if the active Copilot surface supports it
- reopening `/agent` or restarting the Copilot session if the new customizations do not appear immediately
- using `default-orchestrator` as the main entrypoint

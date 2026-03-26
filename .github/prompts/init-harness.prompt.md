---
name: init-harness
description: Install the Copilot Station harness into the current workspace so the workspace gets the baked agents, skills, prompts, and instructions.
agent: agent
---

Initialize the current workspace with the Copilot Station harness.

Steps:

1. Run the shell command `init-harness`.
2. Let it copy the baked harness assets into the current workspace:
   - `.github/agents/`
   - `.github/skills/`
   - `.github/prompts/`
   - `.github/copilot-instructions.md`
3. Verify that these files now exist:
   - `.github/agents/default-orchestrator.agent.md`
   - `.github/skills/init-harness/SKILL.md`
   - `.github/prompts/init-harness.prompt.md`
4. Summarize what was installed.
5. Tell the user to run `/skills reload` if their Copilot surface supports it, or restart the Copilot session if discovery does not refresh immediately.
6. Recommend `default-orchestrator` as the next agent to use.

If the user wants to refresh existing harness files, rerun with `init-harness --force`.

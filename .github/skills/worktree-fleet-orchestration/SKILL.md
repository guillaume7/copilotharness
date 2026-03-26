---
name: worktree-fleet-orchestration
description: Use this skill when a product build should be split across multiple agents or parallel execution environments using git worktrees.
---

Use this skill when a task is large enough to benefit from parallel tracks.

Preferred split:

- UX / product flow lane
- frontend implementation lane
- backend / contract lane
- evaluation / reflection lane

Rules:

1. Split only on clean merge boundaries.
2. Use vertical slices when possible.
3. Keep each worktree focused on one concern.
4. Define a validation gate for each lane.
5. Rejoin with evaluator + reflection before the next major slice.

If a task is too small for real parallelism, do not force a worktree split.

---
name: karpathy-loop
description: Use this skill for implementation or debugging tasks that should follow the inspect -> change -> validate -> reflect loop with narrow checks first.
---

Use this skill whenever a task should be executed through a tight reasoning loop.

Loop:

1. inspect the relevant layer
2. make the smallest useful change
3. run the narrowest convincing validation
4. widen validation only if needed
5. reflect on what the result teaches

In this repository, good validations are usually:

- `bash -n scripts/*.sh`
- `docker compose config`
- `docker build -t copilot-station:test .`
- targeted `docker run ...` CLI probes
- live container smoke checks for `ttyd` and Lightpanda/CDP

Do not jump straight to a broad stack restart if a small CLI or script check can invalidate a hypothesis first.

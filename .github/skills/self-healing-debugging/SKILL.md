---
name: self-healing-debugging
description: Use this skill when the harness, build, runtime, or validation loop is broken and the goal is to repair it with the smallest reliable fix.
---

Use this skill for self-healing loops.

Preferred sequence:

1. reproduce the failure
2. reduce the failing surface
3. locate the root cause
4. apply the smallest robust fix
5. rerun the narrowest convincing validation
6. write back a reusable lesson

In this repository, common self-healing surfaces include:

- Dockerfile layer failures
- runtime user/home/env mismatches
- broken web UI startup
- MCP configuration drift
- Lightpanda / CDP connectivity problems

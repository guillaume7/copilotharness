---
name: frontend-ux-validation
description: Use this skill when validating UX-facing behavior, browser flows, and interaction quality with Playwright MCP and Lightpanda.
---

Use this skill when UI work should be checked through browser automation.

Repository-specific notes:

- Playwright MCP is configured locally.
- It connects to Lightpanda over CDP at `ws://127.0.0.1:9222`.
- Lightpanda is the default browser runtime in this harness.

Typical loop:

1. confirm the relevant service/page can start
2. use browser automation to validate the critical path
3. check interaction, copy, empty states, and failure handling
4. feed issues to evaluator or self-healing agents

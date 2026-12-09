# Autonomous Workflow
Roles: planner selects ready tasks; implementer owns one atomic task; reviewer checks spec/correctness/maintainability/security in fresh context; integrator merges verified work; QA runs seeded match, visual and performance checks. One agent may perform roles sequentially.

State: ready → in_progress → done; in_progress → blocked only with concrete reason; blocked → ready when resolved; ready → deferred with rationale/revisit condition. Never mark done from self-report.

Use task branches or phase integration branch. Focus commits. Targeted checks before merge; phase gate after integration. No force-push shared branches. PR includes task IDs, behavior, tests, screenshots, risks and remaining work.

## Headless asset-tool operation
Treat Sculta as a project build tool, not an interactive artist application. Prefer version-pinned CLI scripts for reproducible generation and CI; use MCP only when it materially improves iterative agent modeling. Use native binary if already available; otherwise use a pinned npm/WASM path when Node 18+ is already installed. Do not silently install system toolchains, alter shell profiles or edit global agent/IDE configuration.

Autonomous execution differs from upstream's interactive setup runbook: inspect prerequisites first; do not ask the user routine install-choice questions. If a required toolchain is missing, record the exact blocker, use an available supported path or continue independent tasks. Do not bypass strict geometry checks.

For every generated asset, retain canonical source, deterministic parameters/seed, tool version, output hashes, logs, geometry inspection, preview and Godot import evidence. Final acceptance occurs in Godot.

Read [Sculta pipeline](../art/sculta-pipeline.md) before asset work. Keep Blender optional and headless when a demonstrated capability gap requires it.

Handoff includes branch/commit, phase/task IDs, changed paths, decisions, exact commands/results, blockers and next ready tasks. Point to canonical docs.

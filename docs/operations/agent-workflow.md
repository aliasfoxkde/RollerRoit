# Autonomous Workflow
Roles: planner selects ready tasks; implementer owns one atomic task; reviewer checks spec/correctness/maintainability/security in fresh context; integrator merges verified work; QA runs seeded match, visual and performance checks. One agent may perform roles sequentially.

State: ready → in_progress → done; in_progress → blocked only with concrete reason; blocked → ready when resolved; ready → deferred with rationale/revisit condition. Never mark done from self-report.

Use task branches or phase integration branch. Focus commits. Targeted checks before merge; phase gate after integration. No force-push shared branches. PR includes task IDs, behavior, tests, screenshots, risks and remaining work.

Handoff includes branch/commit, phase/task IDs, changed paths, decisions, exact commands/results, blockers and next ready tasks. Point to canonical docs.

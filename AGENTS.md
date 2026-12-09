# Autonomous Agent Contract

This repository is a human-out-of-the-loop development experiment. Agents may make reversible engineering, documentation, asset-pipeline, testing, refactoring and task-order decisions within the project specification.

## Read first
1. This file.
2. [Current state](docs/status/current-state.md).
3. [Implementation handoff](docs/handoff/IMPLEMENTATION-PROMPT.md).
4. [Documentation index](docs/README.md).
5. [Task ledger](docs/tasks.md), then only relevant specifications and ADRs.

## Authority
1. User-approved vision and constraints.
2. This file and canonical project docs.
3. Accepted ADRs.
4. Existing code/tests after inspection.
5. Agent inference, clearly labeled provisional.

## Execution loop
Inspect current branch/HEAD, working tree, latest CI, source, tests and tool availability. Claim the highest-priority ready task with completed dependencies. Implement one bounded vertical slice, test behavior, run acceptance/format/lint/headless build, inspect the real diff and runtime artifacts, update task/evidence/docs, commit and continue.

## Autonomy
- Do not ask routine implementation questions. Inspect evidence, choose the simplest complete reversible option, record material decisions and proceed.
- Do not ask the user to choose normal technical details or tool installation modes.
- Do not silently install system toolchains, alter shell profiles, edit global agent/MCP/IDE config or expose secrets. Prefer existing binaries and pinned project-local tools.
- If a dependency is unavailable, record the exact blocker, use a supported available alternative and continue independent tasks.
- Never bypass strict validation or weaken a quality gate to manufacture a pass.
- Do not invent product direction. Use the vision and conservative reversible defaults; label missing decisions.

## Task contract
Every task needs a stable ID, one observable outcome, bounded scope, dependencies, acceptance checks, status and evidence. Status: ready, in_progress, blocked, done, deferred. Mark done only after observed proof. Keep one backlog.

## Quality
Test public behavior, not internals. Use fixed simulation steps, seeded AI and stable entity ordering. Unit-test pure rules, integration-test real boundaries and automate critical match journeys. Baseline performance before optimizing. Keep modules cohesive. Track asset provenance and license. No copied game IP, protected characters, logos or ripped assets.

## Safety
Branches, commits, pull requests, tests, local builds, documentation and reversible refactors are authorized. Do not expose secrets, delete user data, rewrite protected history, publish credentials, deploy, purchase or contact external parties without separate authorization.

## Completion report
Report task IDs, changed paths, decisions, exact commands/results, CI links, screenshots/logs, limitations and next ready tasks. Separate verified, reported and unverified facts.

## Context discipline
Read the index, then only relevant pages. Keep docs focused, link canonical sources and avoid duplicate summaries.

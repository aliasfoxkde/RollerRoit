# Autonomous Agent Contract
Routine development is human-out-of-the-loop. Agents may make reversible implementation, documentation, testing, refactoring and task-order decisions within this spec.

## Authority
1. User-approved vision/constraints. 2. This file and docs index. 3. Accepted ADRs. 4. Existing code/tests after inspection. 5. Agent inference, labeled.
## Loop
Read this file, docs index, phase, task ledger and relevant spec/ADRs. Inspect branch/status/manifests/code. Claim highest-priority ready task with dependencies complete. Implement one bounded vertical slice. Test behavior first when practical. Run acceptance, regression, format, lint and build. Inspect real diff/runtime. Update task/evidence, commit, continue until phase gate or concrete blocker.
## Autonomy
Do not ask routine technical questions. Inspect evidence, choose simplest complete reversible option, record material decisions, proceed. Resolve ambiguity from vision, mechanics and conservative defaults. Never invent product direction; label missing decisions provisional. A blocker names exact missing capability, evidence, attempted alternatives and independent work.
## Task contract
Stable ID, one observable outcome, bounded scope, dependencies, acceptance checks, status and evidence. Status: ready/in_progress/blocked/done/deferred. Done requires observed proof, not self-report.
## Quality
Test public behavior, not internals. Fixed simulation steps and seeded AI. Unit-test pure rules; integration-test boundaries; automate match journeys. Baseline before optimizing. Never weaken gates. Keep modules cohesive. Track asset provenance/license. No copyrighted game assets, logos, likenesses or ripped content.
## Safety
Branches, commits, PRs, tests, local builds and docs are authorized. Do not expose secrets, delete user data, rewrite protected history, publish credentials, or deploy/purchase/contact externally without separate authorization. Respect platform controls.
## Completion report
Task IDs, changed paths, decisions, exact checks/results, evidence, limitations and next tasks. Separate verified/inferred/unverified.
## Context
Read index then relevant pages. Prefer focused docs under 300 lines. Link canonical sources; avoid duplicate summaries.

# Documentation Map

## Product
- [Vision](vision.md) — product pillars, MVP and non-goals.
- [Match rules](rules.md) — teams, scoring, possession and contact.
- [Gameplay systems](gameplay-systems.md) — movement, ball, AI and loop.
- [Controls](controls.md) — keyboard/gamepad mappings.
- [Roster](roster.md) — five role archetypes and character deliverables.
- [Arena](arena.md) — layout, readability and camera.

## Engineering
- [Architecture](architecture.md) — engine, simulation and tool boundaries.
- [Testing](testing.md) — test layers and required journeys.
- [Coverage assessment](status/coverage-assessment.md) — assertion density, behavior-to-suite mapping, gaps.
- [Current state](status/current-state.md) — observed state, failures and limitations.
- [ADRs](decisions/README.md) — durable technical decisions.

## Production
- [Art bible](art/art-bible.md) — cel-shading and visual standards.
- [Asset pipeline](art/asset-pipeline.md) — source, runtime assets and acceptance.
- [Sculta pipeline](art/sculta-pipeline.md) — headless geometry generation.
- [Roadmap](roadmap.md) — phase-level outcomes.
- [Task ledger](tasks.md) — sole actionable backlog.
- [Research](references/README.md) — external tool research.

## Autonomous operations
- [Agent workflow](operations/agent-workflow.md) — roles, task state and handoffs.
- [Quality gates](operations/quality-gates.md) — per-task, PR and phase checks.
- [Accessibility audit](operations/accessibility-audit.md) — WCAG 2.1 AAA mapping and gaps.
- [Code quality audit](operations/code-smell-audit.md) — consolidated four-axis audit findings (standards, spec, architecture, TDD).
- [Implementation handoff prompt](handoff/IMPLEMENTATION-PROMPT.md) — complete copy/paste directive.

Vision/rules define desired behavior; ADRs capture technical choices; roadmap is phase-level; tasks are actionable. Research is not authority until adopted. Update canonical docs instead of creating parallel plans.

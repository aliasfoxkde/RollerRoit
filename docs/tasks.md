# Single Task Ledger
Claim highest-priority ready task with completed dependencies. Set in_progress, implement, run acceptance, record evidence, mark done only after observed proof. Do not create duplicate backlogs.

## Phase 0
### RR-0001 Pin engine/toolchain
P0 · ready · no dependencies. Verify current Godot 4.x stable, renderer, export templates, headless CI and official platform requirements; pin exact version. Acceptance: clean environment imports headlessly; CI asserts version; official sources recorded.
### RR-0002 Project skeleton
P0 · ready · depends RR-0001. Create project, source folders, main scene, settings, input map, placeholder arena. Acceptance: opens, main scene loads, no parse/runtime errors.
### RR-0003 Test harness
P0 · ready · depends RR-0001/0002. Choose compatible test framework or native harness; deterministic runner. Acceptance: CI runs pure-rule and scene smoke tests; failing assertion returns nonzero.
### RR-0004 CI gates
P0 · ready · depends RR-0002/0003. Headless import, tests, format/lint, artifact retention, dependency/version checks. Acceptance: broken import/test/lint fails PR; logs/screenshots retained.
### RR-0005 Asset pipeline
P1 · ready · no dependencies. Asset dirs, manifest schema, provenance/license, SVG validation/contact sheets. Acceptance: sample SVG validates, manifest parses, preview attached to CI.
### RR-0006 Greybox arena
P1 · ready · depends RR-0002. Symmetric arena, center, score zones, barriers, spawns, collision. Acceptance: navigable, zone/spawn queryable, screenshot exists.
### RR-0007 Tuning schema
P1 · ready · depends RR-0002. Typed centralized movement/ball/contact/scoring/clock/AI resources. Acceptance: defaults match specs, invalid ranges rejected, boundary tests pass.

Expand later tasks only after earlier interfaces exist. Each task must have one outcome, scope, dependencies, acceptance and evidence.

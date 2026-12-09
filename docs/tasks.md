# Single Task Ledger
Claim highest-priority ready task with completed dependencies. Set in_progress, implement, run acceptance, record evidence, mark done only after observed proof. Do not create duplicate backlogs.

## Phase 0
### RR-0001 Pin engine/toolchain
P0 · ready · no dependencies. Verify current Godot 4.x stable, renderer, export templates, headless CI and official platform requirements; pin exact version. Verify available host tools without silently installing system toolchains. Acceptance: clean environment imports headlessly; CI asserts version; official sources recorded.

### RR-0002 Project skeleton
P0 · ready · depends RR-0001. Create project, source folders, main scene, settings, input map, placeholder arena. Acceptance: opens, main scene loads, no parse/runtime errors.

### RR-0003 Test harness
P0 · ready · depends RR-0001/0002. Choose compatible test framework or native harness; deterministic runner. Acceptance: CI runs pure-rule and scene smoke tests; failing assertion returns nonzero.

### RR-0004 CI gates
P0 · ready · depends RR-0002/0003. Headless import, tests, format/lint, artifact retention, dependency/version checks. Acceptance: broken import/test/lint fails PR; logs/screenshots retained.

### RR-0005 Asset pipeline contract
P1 · ready · depends RR-0001. Implement manifest schema, asset directory conventions, provenance/license rules, naming, output hashing and validation report format. Document Sculta-first policy and optional specialist fallbacks. Acceptance: schema validates positive and negative fixtures; docs and sample manifest agree.

### RR-0006 Sculta-to-Godot proof
P1 · ready · depends RR-0002/RR-0005. Verify current Sculta release and supported platform install path; use already-installed native binary or pinned npm/WASM if Node 18+ exists. Do not silently install Rust/Node/system packages or modify global agent configuration. Generate one multi-part hard-surface prop and one representative organic/character proxy from versioned `.sculta` source; strict eval, inspect/lint, preview, GLB export, Godot import, material/axis/unit/pivot checks, screenshots and reproducibility test. Measure cold start, generation time, memory and model/token usage where measurable. Compare whether organic asset needs Blender or another specialist. Record exact versions, commands, results and limitations. Acceptance: repeatable clean run; strict invariants pass; imported assets match dimensions/material expectations; evidence committed. If Sculta unavailable, record exact blocker and continue independent tasks.

### RR-0007 Greybox arena
P1 · ready · depends RR-0002. Symmetric arena, center, score zones, barriers, spawns, collision. Acceptance: navigable, zone/spawn queryable, screenshot exists.

### RR-0008 Tuning schema
P1 · ready · depends RR-0002. Typed centralized movement/ball/contact/scoring/clock/AI resources. Acceptance: defaults match specs, invalid ranges rejected, boundary tests pass.

Expand later tasks only after earlier interfaces exist. Each task must have one outcome, scope, dependencies, acceptance and evidence.

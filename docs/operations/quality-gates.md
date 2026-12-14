# Quality Gates

## Per task
Acceptance mapped to checks; formatter/linter pass; targeted/regression tests pass; no unexplained warnings; diff checked for unrelated changes/secrets/generated noise; docs/task ledger accurate.

## Repository hygiene
- Godot .godot/ cache and local editor state are never committed.
- Generated source/runtime assets are separated; canonical source/manifests remain versioned.
- CI pins/asserts tool versions.
- CI uploads actual test logs/reports/screenshots, not transient engine caches.

## Asset gates
- Editable source is versioned and regenerates output.
- Generator versions and parameters are pinned/recorded.
- Sculta strict invariants and deterministic lint pass; strict mode is never disabled to bypass failure.
- Bounds, units, axes, pivots, node names, normals, UVs and materials round-trip.
- GLB imports into Godot without errors; in-engine screenshot retained.
- Characters additionally validate skeleton, weights, clips, collision and deformation during representative skating poses.
- Provenance/license and all external dependencies are recorded.
- Sculta previews are supplementary; Godot is final visual authority.

## Pull request
Clean headless import; full tests; scene smoke; static/dependency checks; relevant gameplay scenario; screenshots for visible changes; independent spec/test review.

## Local tooling notes
- **GitForge `check`**: not applicable to Godot projects. GitForge's dependency-graph detection assumes Rust/Cargo workspaces and fails on Godot projects (tries to run `cargo fmt`/`clippy`/`test`). The authoritative CI gate is the GitHub Actions workflow (`.github/workflows/ci.yml`), which runs gdlint + Godot headless tests. GitForge is used for repo operations (auth, sync, review), not quality gates, for this project.
- **Aegis**: security scanner with baseline (`assets/reports/aegis_baseline.json`). Scans `game/scripts` only (excludes `.godot` cache). Baseline records 5 false-positive findings (game tuning values misidentified as currency/SQL). Pre-commit hook runs baseline filter.

## Phase
Tasks done or deferred with reason; milestone criteria verified; performance reviewed; no unresolved P0/P1 defects; evidence stored; next tasks actionable.

## Initial performance targets
Provisional 60 FPS / 16.7 ms budget on declared minimum PC; ten skaters without AI spikes; stable frame pacing with p50/p95/p99 reporting; no sustained memory growth in 30-minute soak. Do not hide regressions by silently reducing crowd or visual quality.

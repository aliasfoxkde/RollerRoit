# Quality Gates

## Per task
Acceptance mapped to checks; formatter/linter pass; targeted/regression tests pass; no unexplained warnings; diff checked for unrelated changes/secrets/generated noise; docs/task ledger accurate.

## Asset gates
- Source script or editable specialist source is versioned and regenerates the output.
- Generator versions and parameters are pinned/recorded.
- Sculta strict geometry invariants and deterministic lint pass where applicable; no disabling strict mode to make a test pass.
- Bounds, units, axes, pivots, node names, normals, UVs and material round-trip are checked.
- GLB imports into Godot without errors; in-engine screenshot is retained.
- Character assets additionally validate skeleton, weights, clips, collision and deformation under representative skating poses.
- Asset provenance/license and all external dependencies are recorded.
- Sculta's studio preview is supplementary; Godot is the final visual authority.

## Pull request
Clean headless import; full tests; scene smoke; static/dependency checks; relevant gameplay scenario; screenshots for user-visible changes; independent spec/test review.

## Phase
Tasks done or deferred with reason; milestone criteria verified; performance reviewed; no unresolved P0/P1 defects; evidence stored; next tasks actionable.

## Initial performance targets
Provisional 60 FPS / 16.7 ms budget on declared minimum PC; ten skaters without AI spikes; stable frame pacing with p50/p95/p99 reporting; no sustained memory growth in 30-minute soak. Do not hide regressions by silently reducing crowd or visual quality.

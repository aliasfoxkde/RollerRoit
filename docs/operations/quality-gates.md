# Quality Gates

## Per task
Acceptance mapped to checks; formatter/linter pass; targeted/regression tests pass; no unexplained warnings; diff checked for unrelated changes/secrets/generated noise; docs/task ledger accurate.

## Pull request
Clean headless import; full tests; scene smoke; static/dependency checks; relevant gameplay scenario; screenshots for user-visible changes; independent spec/test review.

## Phase
Tasks done or deferred with reason; milestone criteria verified; performance reviewed; no unresolved P0/P1 defects; evidence stored; next tasks actionable.

## Initial performance targets
Provisional 60 FPS / 16.7 ms budget on declared minimum PC; ten skaters without AI spikes; stable frame pacing with p50/p95/p99 reporting; no sustained memory growth in 30-minute soak. Do not hide regressions by silently reducing crowd or visual quality.

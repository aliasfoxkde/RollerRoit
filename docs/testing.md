# Testing Strategy

## Existing baseline (reported)
The custom harness contains 12 initial checks: five pure-rule, four integration and three scene smoke. The latest implementation commit reports 12/12 core, 34/34 tuning, 25/27 greybox and 71/73 overall. Two greybox tests are failing. These are commit-reported results, not independently rerun during this documentation pass.

## Layers
1. Pure rules: score/clock, zone reset, possession, cooldowns, config validation.
2. Integration: movement, ball attach/flight/catch, contact, AI assignment.
3. Headless match: seeded 5v5 completion, score consistency, restart, deadlock detection.
4. Scene smoke: project loads, arena instantiates, input/HUD bindings valid.
5. Visual: fixed seed/camera captures for outlines, palette, contrast, clipping and HUD.
6. Performance: repeatable ten-skater scenario with p50/p95/p99 frame time.
7. Scripted journeys: kickoff, pass, push, score, overtime and restart.

Use fixed delta, seeded randomness, stable entity ordering and tolerance-bounded physics assertions. Avoid wall-clock sleeps and implementation-coupled mocks.

## Required scenarios
Initialize/kickoff; accelerate/carve/brake/boost/boundary/recover; pickup/pass/catch/miss/intercept/deflect/reset; push hit/miss/cooldown; zone progress and all reset conditions; exactly one point; expiry win/tie/overtime; seeded match termination; restart clears stale state; generated GLB imports and renders in Godot.

## CI evidence
Assert the pinned Godot version, import headlessly, run tests, fail on nonzero exit, and upload actual test logs/reports/screenshots. Do not upload the entire .godot cache.

A green build without gameplay scenario evidence is insufficient for phase completion.

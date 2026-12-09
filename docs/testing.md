# Testing Strategy

## Layers
1. Pure rules: score/clock, zone reset, possession, cooldowns, config validation.
2. Integration: movement, ball attach/flight/catch, contact, AI assignment.
3. Headless match: seeded 5v5 completion, score consistency, restart, deadlock detection.
4. Scene smoke: project loads, arena instantiates, input map and HUD bindings valid.
5. Visual: fixed seed/camera screenshots for outline, palette, contrast, clipping and HUD.
6. Performance: repeatable ten-skater scenario with p50/p95/p99 frame time and raw reports.
7. Scripted journeys: kickoff, pass, push, score, overtime and restart.

Use fixed delta, seeded randomness, stable entity order and tolerance-bounded physics assertions. Avoid wall-clock sleeps.

Required scenarios: initialize→kickoff; accelerate/steer/brake/boost/recover; pickup/pass/catch/intercept/reset; push hit/miss/cooldown; valid zone hold; immediate reset on invalidation; exactly one point; expiry win/tie/overtime; seeded match terminates or reports reproducible deadlock; restart clears stale possession/timer/AI targets.

Green build without gameplay scenario evidence is insufficient for phase completion.

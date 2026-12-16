# Test Coverage Assessment

**Assessed:** 2026-12-16
**Method:** Godot 4.7.2 has no native line-coverage tool. Coverage is assessed as assertion density against the code inventory: every public behavior in the task ledger maps to at least one automated check, and each suite's pass count is verified by headless run.

## Code inventory

| Area | Files | Lines |
|---|---|---|
| Game scripts (`game/scripts/`) | 30 | 4,806 |
| Test scripts (`game/tests/`, `tests/`) | 11 | 4,755 |

## Test inventory (verified 2026-12-16, headless)

| Suite | Checks | Result |
|---|---|---|
| Core harness | 15 | 15/15 |
| Greybox arena | 27 | 27/27 |
| Match loop | 12 | 12/12 |
| Seeded match | 5 | 5/5 |
| Seeded match improved | 6 | 6/6 |
| Abuse cases | 23 | 23/23 |
| Role balance | 50 | 50/50 |
| Soak | 3 | 3/3 |
| Asset validator fixtures | 16 | 16/16 |
| Sculta import | 21 | 21/21 |
| Movement scenarios | 6 | 6/6 |
| Tuning validator | 64 | 64/64 |
| **Aggregate** | **184 tests + 64 tuning checks** | **all pass** |

## Behavior-to-suite mapping

| Behavior | Suite |
|---|---|
| Score/clock/zone/possession rules | Core harness |
| Arena geometry, collision, spawns | Greybox arena |
| Match flow, scoring, restart | Match loop |
| Seeded 5v5 termination, determinism | Seeded match (+improved) |
| Boundary abuse, invalid input, deadlock | Abuse cases |
| Role assignment, team balance | Role balance |
| Memory stability, repeated matches | Soak |
| Asset schema, license, hashing | Asset validator fixtures |
| GLB import, scale, axis, pivot | Sculta import |
| Acceleration, carve, brake, boost | Movement scenarios |
| Tuning ranges, cross-field, negatives | Tuning validator |

## Gaps

1. **Visual regression** — fixed-seed screenshots exist as release evidence but are not asserted automatically in CI (no pixel-diff gate).
2. ~~Performance percentiles~~ — resolved 2026-12-16: soak now records per-tick times and asserts p50/p95/p99 with a p99 < 16 ms gate (60 FPS budget).
3. **Line coverage** — not measurable in-engine; assertion density is the proxy.

These gaps are recorded in the roadmap as future scope; they do not block the offline release.
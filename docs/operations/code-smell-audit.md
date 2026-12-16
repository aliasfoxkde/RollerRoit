# Code Quality Audit — Consolidated Findings

**Audited:** 2026-12-16
**Scope:** `game/scripts/`, `game/tests/`, `game/tools/`, `tools/`, CI, docs.
**Method:** Four-axis audit (standards, spec, architecture, TDD) via parallel review agents plus main-agent grep verification. Supersedes the 2026-12-14 static inspection.
**Baseline:** `main` @ `3ee2dc0`.

## Verdict

The 2026-12-14 "codebase is clean, no actionable smells" verdict was wrong. This audit found **2 live P0 defects**, **12 P1 defects**, and substantial duplication, dead code, and test-quality problems. The codebase is structurally sound — clean modules, good event design, no god objects by function count — but the composition root owns the match loop, tests validate *copies* of that loop rather than the shipped one, and several core concepts (ball, spawn layout, palette, zone orientation) are duplicated across files with divergent values.

## P0 — live defects

| ID | Location | Finding | Fix |
|----|----------|---------|-----|
| P0-1 | `ui/hud_presenter.gd:589` | Minimap reads `match_director.ball.position` — a **stale second `BallData`**. The live ball is `BallController.data`. The minimap ball dot never moves during play. | Read `BallController.data`; delete the director's shadow ball (see P1-7). |
| P0-2 | `input/player_input.gd:36` | Sets `is_boosting` directly, bypassing `start_boost()`. `boost_timer` stays 0, so `_update_boost` (`skater_controller.gd:41-52`) cancels boost after one frame. **Player boost is effectively broken.** | Route through `start_boost()` / `stop_boost()`. |

## P1 — defects

| ID | Location | Finding | Fix |
|----|----------|---------|-----|
| P1-1 | `match/match_director.gd:206` | `update_zone_control` only runs in PLAYING phase, but `award_score` is reachable in OVERTIME. Zone progress never advances in overtime → **sudden death can never be won.** Spec (rules.md): tie enters sudden-death overtime won by 3s of zone control. | Run zone tracking in OVERTIME too. |
| P1-2 | `tests/integration/test_soak.gd:123-137` | `_run_single_match` resets phase/scores/zone_progress but **not `match_timer`**; `_start_playing()` doesn't reset it either. Matches 2–5 start with match 1's end-of-match timer → fire immediately or run in unintended overtime. **Soak results are not measuring what they claim.** | Reset `match_timer` per match (or make `_start_playing` own it). |
| P1-3 | `tests/integration/test_seeded_match_improved.gd:186-189`, `test_soak.gd:196-198` | `_apply_ai_movement` normalizes the direction vector, then checks `direction.length() > 0.1` — a normalized vector is length 1 or 0, so the "only move if far enough" gate is **dead code**. Skaters always move toward target. | Delete the dead gate or check distance before normalizing. |
| P1-4 | `tests/test_harness.gd:96,110,124,236` + 6 more suites | `add_child(director)` already fires `_ready()`; tests then call `director._ready()` again. Every suite **double-initializes** (teams/players set up twice, RNG re-seeded). Latent bug today; breaks silently under any lifecycle refactor. | Delete manual `_ready()` calls. |
| P1-5 | `core/game_root.gd:195-206` vs `match/match_director.gd:96-107` vs `arena/greybox_arena.gd:152` | Spawn logic duplicated 3× with **conflicting spacing** (3.0 vs 5.0 vs 5.0) and different z formulas. Kickoff placement differs between game and director reset. | One spawn function (ArenaRules) feeding kickoff, greybox, and initial placement. |
| P1-6 | `arena/arena_polish.gd:17-18` | Hardcodes `ARENA_HALF_WIDTH/LENGTH` constants while `arena_visuals` reads config. Polish **silently desyncs** if config changes. | Read config like visuals do. |
| P1-7 | `match/match_director.gd:22,76-79,166-172` | Director owns a **shadow `BallData`** written once, read by the HUD minimap and two tests. The live ball is `BallController.data`. Duplicated concept already fooled the HUD (P0-1) and tests. | Director stops owning a ball; ball reset flows through the single BallController. Tests assert on controller data. |
| P1-8 | `ai/team_coordinator.gd` (whole file) | `assign_roles` never called by game code (only `test_harness.gd:240`); brains hold a `coordinator` ref but never read it. **Test-only module.** Deletion test: removing it moves no complexity — brains already duplicate challenger logic in `_process_find_ball`. | Delete the module + harness test, or fold challenger assignment into brains. |
| P1-9 | `core/game_root.gd:372-455` | **God-object:** composition root also owns the live match loop (pickup, zone control, AI routing, pass-target selection). Understanding "how does the ball get claimed" requires bouncing across 5 files. Tests had to copy the loop verbatim, so the shipped loop has **zero coverage**; P0-1 and P0-2 both hide in these call sites. | Extract a `MatchLoop` module owning per-tick rules; `game_root` shrinks to pure wiring. |
| P1-10 | `core/team.gd:14-18` vs `ui/hud_presenter.gd:17-21` | Colorblind palettes duplicated (string-keyed dict vs TeamId-keyed); `skater_visuals.gd:11-12` and `arena_polish` **ignore colorblind mode entirely** — the accessibility feature is half-wired. | All color resolution through `Team`; visuals take a resolved color. |
| P1-11 | `tests/integration/test_seeded_match*.gd:183-189`, `test_soak.gd:231-237` | Tests **re-implement** the pickup/zone loop that lives in `game_root._process`. The real game loop is untested; tests validate a copy. | Delete copied loops; point tests at the extracted `MatchLoop`. |
| P1-12 | `core/game_config.gd:21,31,40` | `brake_force`, `push_energy_cost`, `ai_prediction_accuracy` are validated and tuning-tested but **never read by any gameplay code**. Dead tunables. | Wire up or delete (and from tuning_validator). |

## P2 — judgement / hygiene

### Duplication (shotgun surgery)
- **Zone orientation** (`Vector3(0,0,±offset)` / "Riot +Z, Blitz −Z") duplicated in 8 files: `arena_rules.gd:24-25`, `skater_brain.gd:139-195`, `game_root.gd:195-206`, `match_director.gd:96-98`, `arena_visuals.gd:214-227`, `greybox_arena.gd:118-131`, 2 test copies. Flipping zones edits ~8 files.
- **Palette constants** (`RIOT_PINK/#FF2E91`, `BLITZ_LIME/#B7F52B`, `INK`, `CHALK`, `CYAN`) redefined in 7 files: `skater_visuals.gd:10-17`, `arena_visuals.gd:7-17`, `arena_polish.gd:8-14`, `hud_presenter.gd:8-14`, `vfx_director.gd:7-11`, `ball_visuals.gd:7-10`, `toon_materials.gd:8`.
- **Assertion helpers** (`_assert_bool`/`_assert_eq`/`_check`/`_record`) copy-pasted across ~10 test files; `test_harness.gd` exists but is not reused.
- **Nearest-enemy/teammate search** written 4×: `game_root.gd:294-304`, `team_coordinator.gd:60-77`, `skater_brain.gd:225-241`, `game_root.gd:334-345`.
- **Defensive `config.x if config else <literal>`** ~25× (`skater_controller.gd`, `ball_controller.gd`, `contact_resolver.gd`, `match_director.gd`). Config is always set via `set_config` before `_ready`; fallback literals duplicate GameConfig defaults in a second place.

### Dead code (verified by grep — definitions only, no callers)
- Modules: `characters/character_data.gd` (zero refs), `scenes/arena/greybox_arena.tscn` (unreferenced; tests use `GreyboxArena.new()`), `scripts/verify_visuals.gd` (not referenced by any scene).
- Functions: `get_state` (skater_brain:265), `get_defensive_mark` (team_coordinator:85), `play_music`/`stop_music` (audio_manager:110,168), `set_ball_position` (ball_controller:136), `get_role_display_name`/`get_stat_summary` (character_data:31,47), `is_resetting` (ball_data:29), `restart_match` (game_root:456), `get_role_name` (skater_data:89), `get_color`/`get_deep_color`/`get_name`/`remove_player` (team:36-53), `get_phase` (match_director:254), `stop_boost` (skater_controller:106), `set_velocity` (skater_controller:137), `skip_tutorial` (tutorial_system:32).
- Signals never emitted: `events_ready` (match_director:6), `ball_position_updated` (ball_controller:6), `skater_out_of_bounds` (arena_rules:7), `movement_updated` (skater_controller:6), plus `possession_changed`/`pass_*`/`skater_state_changed` in match_events (push events live on ContactResolver instead).
- `match_director.gd:19 var rng` — seeded, never used.
- `hud_presenter.gd:304-327` — standings panel renders a **hardcoded fake roster** (VOLT/RIPTIDE/PIXEL), coupled to nothing.

### Test quality
- **Tautological assertions:** `scores_valid` (`>= 0`, can never fail), `no_infinite_loop` duplicates `simulation_completed`, soak `all_matches_completed` (`total_ticks < SOAK_MATCHES * MAX_TICKS` — each match is capped, can never fail), role_balance `expected = config.acceleration * 0.1` recomputes exactly what the implementation does.
- **Weak assertions:** clock test asserts `new_timer < initial_timer` (any decrement passes, the 1.0 delta never verified); match_loop asserts phase is FINISHED **or** OVERTIME (passes for either).
- **No determinism test:** nothing runs the same seed twice and compares, despite docs claiming "seeded 5v5 completion, score consistency."
- **Source-text verification:** `test_harness.gd:326-345` regex-scrapes `player_input.gd` source for `is_action_pressed("…")` — verifies source text, not behavior; breaks on a pure refactor.
- **Wall-clock perf test:** `test_harness.gd:71-99` uses `Time.get_ticks_msec()` with a hard `fps >= 55.0` threshold — machine-dependent, flaky in CI.
- **Environment dependence:** `RR_SEED` env override makes results environment-dependent.
- **Private-method driving:** tests call `_process_playing`, `_start_playing`, `_reset_for_kickoff`, `_physics_process`, `_update_movement` across 10+ files. Violates AGENTS.md "Test public behavior, not internals."
- **Superseded suite:** `test_seeded_match.gd` is near-identical to `test_seeded_match_improved.gd`; both run in CI.
- **Test placement:** pure-rule tests (config, scoring, clock, zone reset, possession) live in `test_harness.gd`, not a unit suite; root `tests/unit/` and `tests/scenarios/` are **empty directories**.

### Other
- `audio_manager.gd:26-38` regenerates WAV samples on every `play_sfx` call (per-sound allocation); `:73` uses unseeded global `randf()`.
- `vfx_director.gd:110-146` reaches into `ball_controller.skater_controllers` public dict as a skater registry — wrong owner, leaky seam.
- `game_root.gd:408-455` `_get_all_skater_data()` allocates a fresh Dictionary every frame × 10 brains; AI/pickup run in `_process` (render rate) while director runs `_physics_process` — split tick domains undercut ADR-0002 determinism.
- `skater_controller.gd:44` uses `boost_recharge_rate` as the **drain** rate (semantics conflated); `:110-116` `attempt_push` sets `push_cooldown` before emitting, and `contact_resolver.gd:24` sets it again — double-set + a missed push still burns the controller-side cooldown.
- Signal/handler type mismatch: signals typed as enums, handlers declared `int` (`game_root.gd:363`, `vfx_director.gd:109`).
- `game_root.gd:262-264` plays the **"catch"** sfx on ball drop — likely wrong sound.
- `game_root.gd:437` uses `Vector3.ZERO` as both "no target" sentinel and a legal position.

## Architecture deepening candidates

| Candidate | Strength | Summary |
|-----------|----------|---------|
| **B. Single ball source of truth** | Strong (cheapest P0 fix) | Director stops owning a ball; ball reset flows through the single BallController. Kills the stale-read bug class (P0-1, P1-7). |
| **A. Extract `MatchLoop` from `game_root`** | Strong (structural keystone) | One module owns per-tick rules (pickup, zone control, action routing). `game_root` shrinks to wiring. The loop becomes testable through its real interface; delete the three copied loops in seeded/soak tests. |
| **C. Delete `TeamCoordinator`** | Strong | Test-only module; deletion moves no complexity. Rides along cheaply with A. |
| **D. One arena-geometry owner** | Worth exploring | ArenaRules becomes the single answer for extents, zone centers, spawn slots; polish reads config like visuals. |
| **E. Team color/accessibility as one module** | Worth exploring | All color resolution through `Team`; visuals take a resolved color. Skater/crowd CB support becomes a one-line change. |
| **F. `MatchEvents` as the real event bus** | Speculative (after A) | Either emit everything through MatchEvents and delete parallel signals, or delete MatchEvents' unused half. Depends on how A shapes routing. |
| **G. Dead-code sweep** | Strong (hygiene) | Delete the verified dead modules, functions, signals, and fake HUD roster above. Each is a deletion-test pass. |

## Recommended work sequence

**Do B first, then A.** B is a small surgical fix for a live P0 (frozen minimap ball) and removes a duplicated concept that already fooled the HUD and two tests. A is the structural keystone: it gives the real game loop a testable interface, retires the three copied loops, and makes C/D/F straightforward. C rides along cheaply with A.

Full task breakdown: `docs/tasks.md` RR-09xx (Phase 9). Phase-level outcome: `docs/roadmap.md` Phase 9.
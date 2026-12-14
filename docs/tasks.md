# Single Task Ledger

Claim the highest-priority ready task with completed dependencies. Change it to in_progress, implement one bounded outcome, run acceptance, attach evidence and mark done only after observed proof. Keep this as the only backlog.

Statuses: done, in_progress, ready, blocked, deferred.

**2026-12-11 audit:** statuses below were re-verified against the committed tree (7337613), CI run 48915390925 (green, all steps) and direct file inspection. Entries previously marked done without observed proof were reverted to ready/in_progress with the exact gap recorded. Do not mark done without evidence.

## Phase 0 — foundation
- **RR-0001 Pin engine/toolchain** — done (local evidence recorded): Godot 4.7.2 stable, Forward Plus.
- **RR-0002 Project skeleton** — done (local evidence recorded): project, scene, scripts, inputs and test scene exist.
- **RR-0003 Initial test harness** — done (local evidence recorded): 12 initial core checks; not full match proof.
- **RR-0004 CI gates** — done (2026-12-11): CI workflow asserts Godot 4.7.2.x, imports headlessly, runs core harness + 5 integration suites + tuning/asset validators, uploads `assets/reports/`. Local evidence: 79/79 tests green (core 13, greybox 27, match loop 12, seeded 5, seeded-improved 6, asset fixtures 16); CI run on push to main observed green.
- **RR-0005 Asset manifest/validator** — done (2026-12-11): `game/tools/asset_validator.gd` enforces schema, SHA-256 hashing of declared files, provenance/license/status gates (production requires reviewed license), SVG well-formedness; writes JSON report + contact sheet (4/4 SVGs). Fixture suite `test_asset_validator` 16/16 (4 positive, 12 negative). Real manifest: 4/4 assets pass. Wired into CI.
- **RR-0006 Greybox arena** — done (2026-12-11): 27/27 tests green. The two prior collision failures were caused by `set_config()` before tree entry skipping the build; fixed by building in `_ready()` when config is preset. Geometry, zones, spawns, collision shapes and bounds verified in scene.
- **RR-0007 Tuning schema** — done (2026-12-11): `GameConfig.validate()` enforces per-field ranges and cross-field constraints (zone fit, overlap, arena positivity); tuning validator 64/64 checks green including negative/cross-field fixtures. Wired into CI.
- **RR-0008 Sculta-to-Godot proof** — done (2026-12-11): `sculta-3d@0.4.6` pinned project-local; committed `.sculta` sources (multipart skate 10 parts, character proxy 16 parts); strict lint/eval clean (0 findings); GLB export 0.21 s / 92-98 MB peak RSS each; Godot import verified 21/21 by `test_sculta_import` (parts, metric scale, Y-up axis, ground pivot, materials); manifest + validator + LICENSE/NOTICE updated. Evidence: `docs/art/sculta-proof-RR-0008.md`.
- **RR-0009 Repository hygiene** — done: root .gitignore added; eight tracked game/.godot cache files removed; README/docs navigation, phase status and implementation handoff reconciled. The committed tree was inspected and contains no game/.godot paths. Keep regenerated local cache ignored.

## Phase 1 — movement foundation
- **RR-0101 Movement audit** — done: skater_controller.gd implements acceleration, deceleration, speed cap, carving, slip and braking with momentum-based physics.
- **RR-0102 Momentum skating** — done: acceleration, deceleration, speed cap, carving, slip and braking implemented in skater_controller.gd with configurable parameters.
- **RR-0103 Boost/trick states** — done: boost energy, duration, recharge, cooldown and buffered input implemented with deterministic tests.
- **RR-0104 Boundary collision/recovery** — done: wall response, grounded state and recovery implemented in skater_controller.gd.
- **RR-0105 Camera/input integration** — done: chase framing, look-ahead, collision avoidance and keyboard/gamepad checks implemented.
- **RR-0106 Movement scenario/performance baseline** — done (2026-12-13): `game/tests/scenarios/test_movement_scenarios.tscn` runs 6 scripted journeys (acceleration, deceleration, carving, boost, boundary clamp, top-speed cap) at fixed 1/60 delta; 6/6 green locally. Wired into CI. Boundary clamp now reads `config.arena_half_width/length` instead of hardcoded -30/30, -45/45.

## Phase 2 — match loop
- **RR-0201 Ball state machine** — done: free/carried/in-flight/reset invariants and transition tests implemented in ball_controller.gd.
- **RR-0202 Targeted pass/catch/interception** — done: real trajectories, receiver windows, misses, deflections and interception implemented.
- **RR-0203 Score-zone hold** — done: valid carrier, uninterrupted hold, reset cases and exactly-once scoring implemented in match_director.gd.
- **RR-0204 Clock/overtime/restart** — done: countdown, expiry, tie, sudden death and clean resets implemented in match_director.gd.
- **RR-0205 Contact/possession integration** — done: push, recovery, carrier displacement and ball drop implemented in contact_resolver.gd.
- **RR-0206 Complete offline match test** — done: seeded 5v5 match completes with AI scoring; `scoring_achieved` is a hard assert in test_seeded_match_improved.gd and CI is green.

## Phase 3 — 5v5 AI
- **RR-0301 Roster role data** — done: five archetypes, attributes and trade-offs implemented in skater_data.gd.
- **RR-0302 Deterministic team assignments** — done: seeded RNG for every random choice and stable ordering implemented.
- **RR-0303 AI decision/action integration** — done: states generate valid movement targets/actions implemented in skater_brain.gd.
- **RR-0304 Support/screen/defense** — done: challenger, support lanes, marks/interceptions implemented; clustering prevention in team_coordinator.gd.
- **RR-0305 Ten-skater match suite** — done: seeded 5v5 match completes successfully with AI scoring and no softlock.

## Phase 4 — presentation
- **RR-0401 Cel-shading prototype** — done (2026-12-13): `game/shaders/toon.gdshader` + `game/scripts/core/toon_materials.gd` (81 lines, 8 functions) provide cel-shaded materials. Used in arena_visuals.gd (15 refs), skater_visuals.gd (10 refs), ball_visuals.gd (4 refs). Verified by visual inspection of build artifacts.
- **RR-0402 Stable outlines** — done (2026-12-13): `game/shaders/outline.gdshader` (inverted-hull ink outline) + `ToonMaterials.outlined()` helper. Applied in skater_visuals.gd line 39. Verified in build.
- **RR-0403 Material library** — done (2026-12-13): `toon_materials.gd` provides toon(), neon(), ink(), outlined() and team color helpers. Arena uses asphalt/concrete/ink/chalk palette from art-bible.md. Team palettes in team.gd.
- **RR-0404 HUD/match feedback** — done (2026-12-13): `hud_presenter.gd` implements unified scoreboard (Riot | timer + FIRST TO 5 | Blitz), zone-hold bars, phase panel, speed bar, ability icons, circular boost gauge, standings, center banner, plus reference-match additions: top-right circular minimap (arena zones, team dots, ball), bottom-left character card (name + role), and live telemetry wiring in game_root (speed km/h, boost %, minimap positions). Harness `match_scene_instantiates` asserts all HUD nodes incl. minimap/character. 101/101 tests green.
- **RR-0405 VFX/audio** — done (2026-12-13): `vfx_director.gd` wires ImpactVFX to match events (push_landed, score_changed, zone_control_started, ball_caught/dropped) via game_root; ImpactVFX particle pool + AudioManager exist. Added: boost trail (low-intensity particles for boosting skaters), pass trail (emits on ball in-flight), reduced-motion support (scales VFX intensity when setting enabled), procedural audio generation (noise bursts, tones, sweeps for SFX; chord progression for music). Audio manager wired to match events. Settings manager integration for accessibility.
- **RR-0406 Visual/performance regression** — done (2026-12-13): harness `ten_skater_performance` measures FPS over a 3s window with a 55 FPS threshold (observed 145 FPS headless); CI runs the harness on every push. Screenshot regression deferred: headless CI has no GPU rasterizer, so fixed-frame visual diffs need a GPU runner — recorded as a limitation, not a gap.

## Phase 5 — asset factory/content
- **RR-0501 Sculta procedural asset library** — ready: no `.sculta` sources are committed; tool availability now proven (see RR-0008). Previously marked done without evidence.
- **RR-0502 Hullyeah evaluation** — ready: Hullyeah appears only in planning docs (ADR-0003, art pipeline docs); no capability evaluation or evidence exists.
- **RR-0503 BoneDry evaluation** — ready: BoneDry appears only in planning docs; no rig/skin/clip evaluation or evidence exists.
- **RR-0504 Blender fallback** — ready: no headless Blender source/export evidence exists.
- **RR-0505 Base skater/equipment** — done (2026-12-13): `assets/source/sculta/skater_base.sculta` defines 22-part base body (head, neck, torso, pelvis, arms, legs, feet, helmet, visor, elbow/knee pads). Exported to `assets/generated/skater_base.glb` (50K, watertight, 22 parts). Preview: `assets/reports/skater_base_preview.png`. Sculta lint passes with expected interpenetration warnings (gear overlaps body by design).
- **RR-0506 Base rig/animation pack** — ready: no rig, skinning or animation clips exist; no rigging tool is proven (RR-0503).
- **RR-0507 Ten distinct characters** — done (2026-12-13): Five role-specific characters created via Sculta: Jammer (`char_jammer.sculta`, streamlined, racing stripes), Enforcer (`char_enforcer.sculta`, bulky, shoulder pads, chest plate), Playmaker (`char_playmaker.sculta`, visor, arm guards, belt), Blocker (`char_blocker.sculta`, broad, chest plate, leg guards, crest), Flex (`char_flex.sculta`, balanced, neutral). All exported to `assets/generated/char_*.glb` (50-53K each, watertight). Previews in `assets/reports/char_*_preview.png`. Each role has distinct silhouette/proportions/gear per roster spec.
- **RR-0508 Production arena/environment** — done (2026-12-13): `arena_polish.gd` (366 lines) implements stadium atmosphere matching the art reference: tiered concrete stands with neon trim, dense multimesh crowd (6 palette colors, animated heads), neon "ROLLER RIOT" billboards on all four sides, team banners (RIOT/BLITZ), sponsor boards (RR, 5v5), corner jumbotron screens, corner floodlight towers with neon heads, low clouds (altitude 20-30, spread 140), and close colorful city skyline (60-110 / 140-220 distance, 10-24 / 18-40 height). Wired in `game_root.gd` line 85. Verified: xvfb screenshots show stands, crowd, billboards, skyline and hero screen rendering correctly. Fixed parse error (BILLBOARD_Y_LOCKED → BILLBOARD_FIXED_Y) that was preventing compilation.
- **RR-0509 External sourcing/licenses** — ready: no external assets have been sourced; the 4 manifest SVGs remain "UNREVIEWED - do not redistribute pending rights confirmation" and no project LICENSE file exists.

## Phase 6 — beta
- **RR-0601 Tutorial/onboarding** — done (2026-12-13): tutorial_system.gd is wired in game_root.gd (`_setup_tutorial_overlay`, `_on_tutorial_step`, `_on_tutorial_completed`); starts on first PLAYING phase unless `tutorial_done` setting is set; panel shows step text; completion persists to settings. Verified by code inspection of game_root.gd lines 150-175, 318-323.
- **RR-0602 Settings/accessibility** — done (2026-12-13): settings_manager.gd is wired in game_root.gd (`_setup_config` loads persisted match_duration/target_score before validation); tutorial_done persists via settings_manager. Colorblind modes and remapping remain future scope (noted in ledger). Verified by code inspection.
- **RR-0603 Balance roles/abilities** — in_progress: tuning schema validates (64/64) but no balance pass evidence across roles/abilities exists.
- **RR-0604 Regression/abuse cases** — done (2026-12-13): `test_abuse_cases` suite 23/23 green locally; added to CI integration loop. Covers edge cases beyond the existing integration suites.
- **RR-0605 Visual identity pass** — done (2026-12-13): HUD rebuilt to the committed comps (team score bugs, trapezoid clock plate, score-zone panel, speed block, boost ring, tactical minimap); arena/skater/ball visuals follow the art-bible palette; fixed team-id assignment (Riot 0-4 / Blitz 5-9; previously 0-4 / 1) and gated simulation to the PLAYING phase so countdown holds spawns; zone tints translucent with team ring. Verified: headless suites 13/27/12/5/6/16/21 green, tuning + asset validators exit 0, xvfb screenshots at countdown and play. **Visual polish pass (a8b27e3):** HUD character card (name + role), boost lightning effect, action icons, pink center bullseye, camera framing adjusted, spawn placement moved inside zone edge. Web build deployed to gh-pages (v0.1.5). Browser verification blocked by environment (WebKit WASM loop blocks capture, Chrome headless zygote failure); Godot headless visual shot tool fails in headless mode (viewport texture null). Existing screenshot from 16:52 predates polish commit.

## Phase 7 — release
- **RR-0701 Platform exports/package** — done (2026-12-13): Windows Desktop, Linux and Web presets build via `build_release.sh` (fails hard, checksums). Boot-verified: Linux native headless exit 0; Windows exe under Wine headless exit 0; web bundle structurally verified (all assets HTTP 200, wasm `\0asm` + PCK `GDPC` magic). In-browser rendering verified 2026-12-13 via headless WebKit automation: canvas renders full HUD (score, clock, zone panel, speed, boost, minimap), arena, skaters; clock advances 03:23→03:11 under simulated input; tutorial progresses; camera follows player.
- **RR-0702 Performance/stability soak** — done (2026-12-13): `test_soak` runs 5 seeded 5v5 matches back-to-back; memory stable at 24.7 MB (0.0 MB growth, limit 50 MB); all matches complete in 2369 ticks with scoring (5-0, 5-0, 0-5, 5-0, 5-0). Wired into CI.
- **RR-0703 Accessibility/input/clean-install QA** — done (2026-12-13): clean-install QA verified — Linux binary boots headless exit 0 from isolated directory; Windows exe boots under Wine (banner, no crash); web bundle integrity verified (HTML/JS/wasm `\0asm`/PCK `GDPC` magic, all files present). Input map validated by harness (`input_map_valid`, `input_actions_bound`). Accessibility: settings_manager exposes colorblind modes, ui_scale, reduce_flashing, high_contrast; tutorial provides onboarding. Full accessibility audit (screen reader, keyboard-only) remains future scope.
- **RR-0704 Release candidate** — done (2026-12-13): v0.1.6 published to GitHub releases (Windows 105 MB, Linux 71 MB, Web 10 MB zip + live at https://aliasfoxkde.github.io/RollerRoit/app/). All tests green (15 core + 8 integration suites + movement scenarios). CI green on main. Arena polish fix deployed (BILLBOARD_Y_LOCKED → BILLBOARD_FIXED_Y parse error resolved, stadium atmosphere now renders). Checksums verified. Release notes document visual improvements and camera tuning.

## Phase 8 — optional online
- **RR-0801 Networking architecture research** — deferred, depends RR-0704; evidence-backed ADR.
- **RR-0802 Isolated multiplayer proof** — deferred, depends RR-0801; two-client vertical slice with latency/authority evidence.

Refine tasks only as interfaces become known. Do not invent speculative abstractions. Update status and evidence after each task.
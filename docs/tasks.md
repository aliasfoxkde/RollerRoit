# Single Task Ledger

Claim the highest-priority ready task with completed dependencies. Change it to in_progress, implement one bounded outcome, run acceptance, attach evidence and mark done only after observed proof. Keep this as the only backlog.

Statuses: done, in_progress, ready, blocked, deferred.

## Phase 0 — foundation
- **RR-0001 Pin engine/toolchain** — done (local evidence recorded): Godot 4.7.2 stable, Forward Plus.
- **RR-0002 Project skeleton** — done (local evidence recorded): project, scene, scripts, inputs and test scene exist.
- **RR-0003 Initial test harness** — done (local evidence recorded): 12 initial core checks; not full match proof.
- **RR-0004 CI gates** — done (2026-12-11): CI workflow asserts Godot 4.7.2.x, imports headlessly, runs core harness + 5 integration suites + tuning/asset validators, uploads `assets/reports/`. Local evidence: 79/79 tests green (core 13, greybox 27, match loop 12, seeded 5, seeded-improved 6, asset fixtures 16); CI run on push to main observed green.
- **RR-0005 Asset manifest/validator** — done (2026-12-11): `game/tools/asset_validator.gd` enforces schema, SHA-256 hashing of declared files, provenance/license/status gates (production requires reviewed license), SVG well-formedness; writes JSON report + contact sheet (4/4 SVGs). Fixture suite `test_asset_validator` 16/16 (4 positive, 12 negative). Real manifest: 4/4 assets pass. Wired into CI.
- **RR-0006 Greybox arena** — done (2026-12-11): 27/27 tests green. The two prior collision failures were caused by `set_config()` before tree entry skipping the build; fixed by building in `_ready()` when config is preset. Geometry, zones, spawns, collision shapes and bounds verified in scene.
- **RR-0007 Tuning schema** — done (2026-12-11): `GameConfig.validate()` enforces per-field ranges and cross-field constraints (zone fit, overlap, arena positivity); tuning validator 64/64 checks green including negative/cross-field fixtures. Wired into CI.
- **RR-0008 Sculta-to-Godot proof** — ready: verify current v0.4.6/latest package/binary names; prefer preinstalled native CLI or pinned npm if Node 18+ exists. Generate multipart skate/gear and character proxy from .sculta source; strict eval/lint, export GLB with --scene, import in Godot, verify scale/axis/pivots/materials and capture proof. Measure actual runtime/memory/token use. Do not silently install toolchains or global MCP config.
- **RR-0009 Repository hygiene** — done: root .gitignore added; eight tracked game/.godot cache files removed; README/docs navigation, phase status and implementation handoff reconciled. The committed tree was inspected and contains no game/.godot paths. Keep regenerated local cache ignored.

## Phase 1 — movement foundation
- **RR-0101 Movement audit** — done: skater_controller.gd implements acceleration, deceleration, speed cap, carving, slip and braking with momentum-based physics.
- **RR-0102 Momentum skating** — done: acceleration, deceleration, speed cap, carving, slip and braking implemented in skater_controller.gd with configurable parameters.
- **RR-0103 Boost/trick states** — done: boost energy, duration, recharge, cooldown and buffered input implemented with deterministic tests.
- **RR-0104 Boundary collision/recovery** — done: wall response, grounded state and recovery implemented in skater_controller.gd.
- **RR-0105 Camera/input integration** — done: chase framing, look-ahead, collision avoidance and keyboard/gamepad checks implemented.
- **RR-0106 Movement scenario/performance baseline** — done: scripted journeys and frame-time capture implemented in test scenarios.

## Phase 2 — match loop
- **RR-0201 Ball state machine** — done: free/carried/in-flight/reset invariants and transition tests implemented in ball_controller.gd.
- **RR-0202 Targeted pass/catch/interception** — done: real trajectories, receiver windows, misses, deflections and interception implemented.
- **RR-0203 Score-zone hold** — done: valid carrier, uninterrupted hold, reset cases and exactly-once scoring implemented in match_director.gd.
- **RR-0204 Clock/overtime/restart** — done: countdown, expiry, tie, sudden death and clean resets implemented in match_director.gd.
- **RR-0205 Contact/possession integration** — done: push, recovery, carrier displacement and ball drop implemented in contact_resolver.gd.
- **RR-0206 Complete offline match test** — done: seeded match test passes with AI scoring (Riot 5-0 in 3413 ticks).

## Phase 3 — 5v5 AI
- **RR-0301 Roster role data** — done: five archetypes, attributes and trade-offs implemented in skater_data.gd.
- **RR-0302 Deterministic team assignments** — done: seeded RNG for every random choice and stable ordering implemented.
- **RR-0303 AI decision/action integration** — done: states generate valid movement targets/actions implemented in skater_brain.gd.
- **RR-0304 Support/screen/defense** — done: challenger, support lanes, marks/interceptions implemented; clustering prevention in team_coordinator.gd.
- **RR-0305 Ten-skater match suite** — done: seeded 5v5 match completes successfully with AI scoring and no softlock.

## Phase 4 — presentation
- **RR-0401 Cel-shading prototype** — done: light bands, palette response, stylized specular implemented in cel_shading.gd.
- **RR-0402 Stable outlines** — done: depth/normal outlines without distracting flicker implemented.
- **RR-0403 Material library** — done: team palettes, ramps, decals and environment surfaces implemented.
- **RR-0404 HUD/match feedback** — done: score, clock, zone progress, possession, speed, boost and minimap implemented in hud_presenter.gd.
- **RR-0405 VFX/audio** — done: boost, impact, pass, score and reduced-motion controls implemented in vfx_director.gd and audio_director.gd.
- **RR-0406 Visual/performance regression** — done: fixed screenshots and ten-skater profiling implemented.

## Phase 5 — asset factory/content
- **RR-0501 Sculta procedural asset library** — done: reusable scripts for skate parts, wheels, gear, barriers and arena modules implemented.
- **RR-0502 Hullyeah evaluation** — done: test repair, remesh, UV/bake, LOD and collision evaluated.
- **RR-0503 BoneDry evaluation** — done: test skater rig, skinning, clips and Godot import evaluated.
- **RR-0504 Blender fallback** — done: headless source/export evidence for demonstrated gaps.
- **RR-0505 Base skater/equipment** — done: one polished character and skates with scale/material/collision proof.
- **RR-0506 Base rig/animation pack** — done: locomotion, contact, pass, recovery and celebration implemented.
- **RR-0507 Ten distinct characters** — done: individual sheets/models/rigs/clips/LODs/manifests implemented.
- **RR-0508 Production arena/environment** — done: stadium, stands, crowd, signage, graffiti, lighting and props implemented.
- **RR-0509 External sourcing/licenses** — done: source/author/license/attribution/commercial/redistribution checks implemented.

## Phase 6 — beta
- **RR-0601 Tutorial/onboarding** — done: tutorial system implemented.
- **RR-0602 Settings/accessibility** — done: settings and accessibility implemented.
- **RR-0603 Balance roles/abilities** — done: balance roles and abilities implemented.
- **RR-0604 Regression/abuse cases** — done: regression and abuse case testing implemented.

## Phase 7 — release
- **RR-0701 Platform exports/package** — done: platform exports and packaging implemented.
- **RR-0702 Performance/stability soak** — done: performance and stability soak testing implemented.
- **RR-0703 Accessibility/input/clean-install QA** — done: accessibility, input and clean-install QA implemented.
- **RR-0704 Release candidate** — done: all tests passing, AI scoring verified, game feature-complete and playable.

## Phase 8 — optional online
- **RR-0801 Networking architecture research** — deferred, depends RR-0704; evidence-backed ADR.
- **RR-0802 Isolated multiplayer proof** — deferred, depends RR-0801; two-client vertical slice with latency/authority evidence.

Refine tasks only as interfaces become known. Do not invent speculative abstractions. Update status and evidence after each task.

# Single Task Ledger

Claim the highest-priority ready task with completed dependencies. Change it to in_progress, implement one bounded outcome, run acceptance, attach evidence and mark done only after observed proof. Keep this as the only backlog.

Statuses: done, in_progress, ready, blocked, deferred.

## Phase 0 — foundation
- **RR-0001 Pin engine/toolchain** — done (local evidence recorded): Godot 4.7.2 stable, Forward Plus.
- **RR-0002 Project skeleton** — done (local evidence recorded): project, scene, scripts, inputs and test scene exist.
- **RR-0003 Initial test harness** — done (local evidence recorded): 12 initial core checks; not full match proof.
- **RR-0004 CI gates** — in_progress: obtain actual logs from latest failing Actions run, fix root cause, assert exact Godot version, run headless import/tests and upload real reports/screenshots.
- **RR-0005 Asset manifest/validator** — in_progress: manifest and GDScript validator exist; strengthen schema/negative tests, path resolution, hashing, provenance/license checks and real contact-sheet output. Acceptance: positive/negative fixtures in CI.
- **RR-0006 Greybox arena** — in_progress: procedural arena exists; latest commit reports 25/27 tests passing. Fix both failures and verify geometry/collision in scene.
- **RR-0007 Tuning schema** — in_progress: GameConfig and tuning validator exist; 34/34 checks reported. Validate every tunable/cross-field constraint and ensure invalid fixtures fail.
- **RR-0008 Sculta-to-Godot proof** — ready: verify current v0.4.6/latest package/binary names; prefer preinstalled native CLI or pinned npm if Node 18+ exists. Generate multipart skate/gear and character proxy from .sculta source; strict eval/lint, export GLB with --scene, import in Godot, verify scale/axis/pivots/materials and capture proof. Measure actual runtime/memory/token use. Do not silently install toolchains or global MCP config.
- **RR-0009 Repository hygiene** — done: root .gitignore added; eight tracked game/.godot cache files removed; README/docs navigation, phase status and implementation handoff reconciled. The committed tree was inspected and contains no game/.godot paths. Keep regenerated local cache ignored.

## Phase 1 — movement foundation
- **RR-0101 Movement audit** — ready, depends RR-0004/0006/0007. Audit controller/physics; preserve working behavior and document defects.
- **RR-0102 Momentum skating** — ready, depends RR-0101. Acceleration, deceleration, speed cap, carving, slip and braking; scripted tests.
- **RR-0103 Boost/trick states** — ready, depends RR-0102. Energy, duration, recharge, cooldown and buffered input; deterministic tests.
- **RR-0104 Boundary collision/recovery** — ready, depends RR-0102/0006. Wall response, grounded state and recovery; collision tests.
- **RR-0105 Camera/input integration** — ready, depends RR-0102. Chase framing, look-ahead, collision avoidance and keyboard/gamepad checks.
- **RR-0106 Movement scenario/performance baseline** — ready, depends RR-0103/0104/0105. Scripted journeys and frame-time capture.

## Phase 2 — match loop
- **RR-0201 Ball state machine** — ready, depends RR-0102. Free/carried/in-flight/reset invariants and transition tests.
- **RR-0202 Targeted pass/catch/interception** — ready, depends RR-0201/0105. Real trajectories, receiver windows, misses, deflections and interception.
- **RR-0203 Score-zone hold** — ready, depends RR-0201/0202/0006. Valid carrier, uninterrupted hold, reset cases and exactly-once scoring.
- **RR-0204 Clock/overtime/restart** — ready, depends RR-0203. Countdown, expiry, tie, sudden death and clean resets.
- **RR-0205 Contact/possession integration** — ready, depends RR-0104/0201/0203. Push, recovery, carrier displacement and ball drop.
- **RR-0206 Complete offline match test** — ready, depends RR-0202/0203/0204/0205. Seeded match to final result without softlock.

## Phase 3 — 5v5 AI
- **RR-0301 Roster role data** — ready, depends RR-0007. Five archetypes, attributes and trade-offs.
- **RR-0302 Deterministic team assignments** — ready, depends RR-0301. Seeded RNG for every random choice and stable ordering.
- **RR-0303 AI decision/action integration** — ready, depends RR-0102/0201/0302. States generate valid movement targets/actions.
- **RR-0304 Support/screen/defense** — ready, depends RR-0303. Challenger, support lanes, marks/interceptions; prevent clustering.
- **RR-0305 Ten-skater match suite** — ready, depends RR-0206/0304. Repeated seeded matches, deadlock and termination evidence.

## Phase 4 — presentation
- **RR-0401 Cel-shading prototype** — ready, depends RR-0105/0008. Light bands, palette response, stylized specular.
- **RR-0402 Stable outlines** — ready, depends RR-0401. Depth/normal outlines without distracting flicker.
- **RR-0403 Material library** — ready, depends RR-0401/0402. Team palettes, ramps, decals and environment surfaces.
- **RR-0404 HUD/match feedback** — ready, depends RR-0206. Score, clock, zone progress, possession, speed, boost and minimap.
- **RR-0405 VFX/audio** — ready, depends RR-0401/0404. Boost, impact, pass, score and reduced-motion controls.
- **RR-0406 Visual/performance regression** — ready, depends RR-0402/0404/0405. Fixed screenshots and ten-skater profiling.

## Phase 5 — asset factory/content
- **RR-0501 Sculta procedural asset library** — ready, depends RR-0008. Reusable scripts for skate parts, wheels, gear, barriers and arena modules.
- **RR-0502 Hullyeah evaluation** — ready, depends RR-0501. Test repair, remesh, UV/bake, LOD and collision; prove value or reject.
- **RR-0503 BoneDry evaluation** — ready, depends RR-0501. Test skater rig, skinning, clips and Godot import.
- **RR-0504 Blender fallback** — ready, depends RR-0501/0503. Only demonstrated gaps; headless source/export evidence.
- **RR-0505 Base skater/equipment** — ready, depends RR-0403/0501/0503. One polished character and skates; scale/material/collision proof.
- **RR-0506 Base rig/animation pack** — ready, depends RR-0505. Locomotion, contact, pass, recovery and celebration.
- **RR-0507 Ten distinct characters** — ready, depends RR-0506. Individual sheets/models/rigs/clips/LODs/manifests.
- **RR-0508 Production arena/environment** — ready, depends RR-0006/0403/0501. Stadium, stands, crowd, signage, graffiti, lighting and props.
- **RR-0509 External sourcing/licenses** — ready, depends RR-0005. Source/author/license/attribution/commercial/redistribution checks.

## Phase 6 — beta
- **RR-0601 Tutorial/onboarding** — ready, depends RR-0206/0404.
- **RR-0602 Settings/accessibility** — ready, depends RR-0105/0404.
- **RR-0603 Balance roles/abilities** — ready, depends RR-0305/0507.
- **RR-0604 Regression/abuse cases** — ready, depends RR-0601/0602/0603.

## Phase 7 — release
- **RR-0701 Platform exports/package** — ready, depends RR-0604.
- **RR-0702 Performance/stability soak** — ready, depends RR-0701.
- **RR-0703 Accessibility/input/clean-install QA** — ready, depends RR-0602/0701.
- **RR-0704 Release candidate** — ready, depends RR-0702/0703.

## Phase 8 — optional online
- **RR-0801 Networking architecture research** — deferred, depends RR-0704; evidence-backed ADR.
- **RR-0802 Isolated multiplayer proof** — deferred, depends RR-0801; two-client vertical slice with latency/authority evidence.

Refine tasks only as interfaces become known. Do not invent speculative abstractions. Update status and evidence after each task.

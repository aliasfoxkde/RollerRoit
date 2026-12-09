# Initial Technical Architecture

## Engine
The checked-in project baseline is Godot 4.7.2 stable, Forward Plus, GDScript. The bootstrap report records 4.7.2.stable.official.ed1daf0bf. CI must assert exact version; latest workflow still fails. Do not add Rust/GDExtension or change engines without profiling or a verified blocker.

## Runtime boundaries
GameRoot; MatchDirector; SkaterController; BallController; ContactResolver; TeamCoordinator; SkaterBrain; ArenaRules; HudPresenter; Audio/VFX directors. Keep gameplay state authoritative in game systems. Publish typed events; UI/VFX/audio consume them without mutating rules.

## Simulation
Fixed-step gameplay rules, render-rate interpolation, explicit serializable state transitions, seeded randomness and stable entity ordering. Isolate physics-dependent movement. Remove global/unseeded randomness from deterministic match systems.

## Asset toolchain
Sculta is preferred for headless procedural geometry; canonical source is versioned .sculta, GLB is validated in Godot. Hullyeah is a candidate mesh-conditioning stage; BoneDry a candidate rigging/animation stage; each needs proof. Blender is optional specialist tooling for demonstrated gaps and must be headless/scriptable. All asset tools are build-time tools, never shipped runtime dependencies.

## Multiplayer seam
MVP offline. Keep rules/player commands independent of UI/device. Networking requires a later ADR covering authority, prediction/reconciliation, lag compensation, anti-cheat, reconnect and deployment.

## Performance
Provisional 60 FPS on declared minimum PC with ten skaters. Measure CPU/GPU frame time, draw calls, overdraw, physics, AI, memory and load time.

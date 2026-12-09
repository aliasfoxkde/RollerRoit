# Initial Technical Architecture

## Engine
Provisional default: Godot 4.x 3D, GDScript orchestration. Open-source, rapid iteration, headless automation and manageable scope. Not an existing implementation fact. First task verifies current official stable version, renderer, export templates and CI, then pins exact version. No Rust/GDExtension until profiling proves need.

## Boundaries
GameRoot (composition/lifecycle); MatchDirector (phase/clock/score/restart); SkaterController (locomotion/actions); BallController (possession/flight); ContactResolver (push/block); TeamCoordinator (tactics); SkaterBrain (agent state); ArenaRules (boundaries/zones); HudPresenter (read-only UI); Audio/VFX directors (presentation).

Gameplay publishes typed events; UI/VFX/audio consume them. Avoid UI mutation from gameplay internals.

## Simulation
Fixed-step gameplay rules, render-rate interpolation, explicit serializable state transitions, seeded randomness and stable entity ordering. Isolate physics-dependent movement behind narrow interface.

## Asset production toolchain
Sculta is the preferred headless procedural geometry tool; see [ADR-0003](decisions/ADR-0003-sculta.md) and [Sculta pipeline](art/sculta-pipeline.md). Canonical parametric source lives in `assets/source/sculta`; generated GLB is imported into Godot and is not hand-edited as source.

Blender is optional specialist tooling, not a mandatory install or default authoring path. Use it only for demonstrated capability gaps such as advanced organic sculpting, texture painting/baking, specialist rigging/animation or unsupported format repair. Hullyeah/BoneDry are candidates for separately validated conditioning and rigging stages, not assumed dependencies.

The asset toolchain is a development/build-time concern. Shipped gameplay must not depend on Sculta, Blender, MCP or external generation services.

## Multiplayer seam
MVP offline. Keep rules and player commands independent of UI/device. Do not implement networking prematurely. Future ADR covers authority, prediction/reconciliation, lag compensation, anti-cheat, reconnect and deployment.

## Performance
Target 60 FPS on declared minimum PC with ten skaters. Measure CPU/GPU frame time, draw calls, overdraw, physics, AI, memory and load time. Crowd/signage are LOD/instancing candidates.

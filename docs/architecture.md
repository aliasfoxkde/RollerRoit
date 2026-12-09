# Initial Technical Architecture

## Engine
Provisional default: Godot 4.x 3D, GDScript orchestration. Open-source, rapid iteration, headless automation and manageable scope. Not an existing implementation fact. First task verifies current official stable version, renderer, export templates and CI, then pins exact version. No Rust/GDExtension until profiling proves need.

## Boundaries
GameRoot (composition/lifecycle); MatchDirector (phase/clock/score/restart); SkaterController (locomotion/actions); BallController (possession/flight); ContactResolver (push/block); TeamCoordinator (tactics); SkaterBrain (agent state); ArenaRules (boundaries/zones); HudPresenter (read-only UI); Audio/VFX directors (presentation).

Gameplay publishes typed events; UI/VFX/audio consume them. Avoid UI mutation from gameplay internals.

## Simulation
Fixed-step gameplay rules, render-rate interpolation, explicit serializable state transitions, seeded randomness and stable entity ordering. Isolate physics-dependent movement behind narrow interface.

## Multiplayer seam
MVP offline. Keep rules and player commands independent of UI/device. Do not implement networking prematurely. Future ADR covers authority, prediction/reconciliation, lag compensation, anti-cheat, reconnect and deployment.

## Performance
Target 60 FPS on declared minimum PC with ten skaters. Measure CPU/GPU frame time, draw calls, overdraw, physics, AI, memory and load time. Crowd/signage are LOD/instancing candidates.

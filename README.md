# Roller Riot

**A 5v5 high-speed arena roller-derby sports brawler.** Comic-book cel shading, graffiti-charged stadiums and team-first gameplay — developed as an autonomous local-LLM game-production experiment.

> Current state: a Godot prototype, core game modules, greybox arena, asset/tuning validators and test harness exist. This is not yet a complete or visually polished playable game. Phase 0 remains open while two reported greybox tests and GitHub Actions are failing.

## Start here

1. [Autonomous agent contract](AGENTS.md)
2. [Current repository state](docs/status/current-state.md)
3. [Implementation handoff prompt](docs/handoff/IMPLEMENTATION-PROMPT.md)
4. [Documentation map](docs/README.md)
5. [Vision and rules](docs/vision.md) · [Gameplay systems](docs/gameplay-systems.md)
6. [Roadmap](docs/roadmap.md) · [Atomic task ledger](docs/tasks.md)
7. [Architecture](docs/architecture.md) · [Asset pipeline](docs/art/asset-pipeline.md)

## Current milestone

**Phase 0 — close foundation gaps.** Godot 4.7.2, initial match systems, a programmatic arena, validators and tests are checked in. The latest implementation commit reports 71/73 checks, with two greybox failures; its latest Actions run also failed. Fix these from actual logs, complete the Sculta-to-Godot proof, then close Phase 0.

## Asset tools

Sculta is the preferred headless procedural geometry tool. Hullyeah and BoneDry are optional candidates for mesh conditioning and rigging/animation. Blender is an optional headless specialist fallback. Godot is the final runtime/rendering authority.

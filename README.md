# Roller Riot

**A 5v5 high-speed arena roller-derby sports brawler.** Comic-book cel shading, graffiti-charged stadiums and team-first gameplay — developed as an autonomous local-LLM game-production experiment.

> **Status (2026-12-11):** early release candidate **v0.1.2**. The offline match loop, AI, greybox arena, HUD, settings and audio are implemented and test-verified. The game is **not** feature-complete: the arena is greybox, characters are blockout proxies, the tutorial is not wired into scenes, and soak/accessibility QA (RR-0702/RR-0703) is pending. See the [task ledger](docs/tasks.md) for the authoritative status of every system.

## Start here

1. [Autonomous agent contract](AGENTS.md)
2. [Current repository state](docs/status/current-state.md)
3. [Implementation handoff prompt](docs/handoff/IMPLEMENTATION-PROMPT.md)
4. [Documentation map](docs/README.md)
5. [Vision and rules](docs/vision.md) · [Gameplay systems](docs/gameplay-systems.md)
6. [Roadmap](docs/roadmap.md) · [Atomic task ledger](docs/tasks.md)
7. [Architecture](docs/architecture.md) · [Asset pipeline](docs/art/asset-pipeline.md)
8. [Deployment status](DEPLOYMENT_STATUS.md) · [Code audit record](CODE_AUDIT_REPORT.md)

## What is actually in the build

- Complete 5v5 match loop: kickoff, possession, contact/push, scoring, clock, overtime, restart.
- Seeded AI with role assignment and team coordination; seeded matches produce scores and terminate.
- Programmatic greybox arena with collision, zones, spawns and bounds.
- HUD, chase camera, settings persistence and audio scaffolding; tutorial system exists but is **not wired** into scenes (RR-0601).
- Test-verified: core harness 13/13, integration suites 79/79 + Sculta import 21/21, tuning validator 64/64 (local headless runs, 2026-12-11).
- Asset pipeline proven end-to-end: committed `.sculta` sources → sculta-3d 0.4.6 → GLB → Godot import verified ([evidence](docs/art/sculta-proof-RR-0008.md)). Production art (cel shading, final models, rigging, VFX) is not started.

## Releases and play

- GitHub releases: Windows (`.exe`, embedded PCK), Linux (`x86_64`), Web (`.zip`).
- Web build on GitHub Pages: https://aliasfoxkde.github.io/RollerRoit/ (game under `app/`).
- Build from source: `bash build_release.sh` (pinned Godot 4.7.2; see [DEPLOYMENT_STATUS.md](DEPLOYMENT_STATUS.md)).

## Asset tools

Sculta (sculta-3d, GPL-3.0, build-time only) is the proven headless procedural geometry tool. Hullyeah and BoneDry remain unproven candidates for mesh conditioning and rigging/animation. Blender is an optional headless specialist fallback. Godot is the final runtime/rendering authority. See [NOTICE](NOTICE) for third-party licenses.
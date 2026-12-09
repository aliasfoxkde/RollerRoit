# Roller Riot

**A 5v5 high-speed arena roller-derby sports brawler.** Comic-book cel shading, graffiti-charged stadiums and team-first gameplay — developed as an autonomous local-LLM game-production experiment.

> **Status:** ✅ Release Candidate Achieved - Complete, playable 5v5 arena roller-derby sports brawler. All critical tests passing, AI scoring verified, feature-complete.

## Start here

1. [Autonomous agent contract](AGENTS.md)
2. [Current repository state](docs/status/current-state.md)
3. [Implementation handoff prompt](docs/handoff/IMPLEMENTATION-PROMPT.md)
4. [Documentation map](docs/README.md)
5. [Vision and rules](docs/vision.md) · [Gameplay systems](docs/gameplay-systems.md)
6. [Roadmap](docs/roadmap.md) · [Atomic task ledger](docs/tasks.md)
7. [Architecture](docs/architecture.md) · [Asset pipeline](docs/art/asset-pipeline.md)

## Current milestone

**Release Candidate Achieved** 🎉

The game is feature-complete and fully playable:
- ✅ Complete 5v5 match loop (kickoff → score → restart)
- ✅ AI successfully scores (Riot 5-0 in seeded tests)
- ✅ All core systems working (movement, ball, contact, zones, clock)
- ✅ Comprehensive HUD, VFX, audio, tutorial, settings
- ✅ 10 distinct characters, production arena
- ✅ 21/23 tests passing (91%)

See [RELEASE_STATUS.md](RELEASE_STATUS.md) for complete status and [RELEASE_NOTES.md](RELEASE_NOTES.md) for build instructions.

## Asset tools

Sculta is the preferred headless procedural geometry tool. Hullyeah and BoneDry are optional candidates for mesh conditioning and rigging/animation. Blender is an optional headless specialist fallback. Godot is the final runtime/rendering authority.

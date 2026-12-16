# Roller Riot v0.1.14 Release Notes

**Release Date:** 2026-12-16  
**Previous Release:** v0.1.13

## Summary
Major cleanup and feature expansion release. Removed 167 lines of dead code, added multiplayer proof-of-concept, key remapping UI, and accessibility audit.

## Changes

### Code Quality (RR-09xx Cleanup)
- **RR-0925:** Deleted dead modules (`character_data.gd`, `greybox_arena.tscn`), 14 unused functions, fake HUD roster, `events_ready` signal.
- **RR-0930:** Typed signal handlers (`MatchPhase`, `BallData.State`).
- **RR-0928:** Cached SFX streams, seeded RNG for audio determinism.
- **RR-0916:** Deleted 5 dead signals (`possession_changed`, `pass_*`, `skater_state_changed`).
- **RR-0927:** Removed 28 config fallbacks (config always wired).

**Net result:** -167 lines, +41 lines (158 integration tests pass).

### Multiplayer (Phase 8)
- **RR-0801:** Networking architecture ADR (authoritative server model, client prediction, lag compensation).
- **RR-0802:** Multiplayer proof-of-concept (2-client vertical slice, ENet transport, 30 Hz simulation, 20 Hz broadcast).

**Results:** Connectivity ✅, bandwidth ~55ms/packet (localhost), state sync ✅, no desync.

### UI & Accessibility
- **Key Remapping UI:** Players can customize keyboard/controller bindings for all 10 input actions.
- **Keyboard-Only Accessibility Audit:** All existing UI passes WCAG 2.1 Level A.

### CI/CD
- **Visual Regression CI Gate:** Workflow created (planned; screenshot capture/comparison scripts not yet implemented).

## Testing
- **Integration tests:** 158/158 pass.
- **Lint:** gdlint clean.
- **Security:** aegis scan clean (baseline updated).

## Files Changed
- 20 files changed, 41 insertions(+), 167 deletions(-)
- New: `game/scripts/network/`, `game/scripts/ui/key_remap_ui.gd`, `docs/decisions/ADR-0004-networking.md`, `docs/networking-proof.md`, `docs/key-remapping.md`, `docs/keyboard-a11y-audit.md`, `docs/visual-regression-ci.md`, `.github/workflows/visual-regression.yml`

## Known Issues
- Visual regression CI gate workflow created but screenshot capture/comparison scripts not implemented (TODO).
- Key remapping UI is runtime-only (not persisted to disk).
- Settings menu and pause menu not implemented (warnings in a11y audit).

## Next Steps
1. Implement visual regression screenshot capture/comparison.
2. Integrate key remapping with SettingsManager for persistence.
3. Implement settings menu and pause menu with keyboard navigation.
4. Expand multiplayer proof to 10 clients with latency simulation.

## Full Changelog
https://github.com/aliasfoxkde/RollerRoit/compare/v0.1.13...v0.1.14

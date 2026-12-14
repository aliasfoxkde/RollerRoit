# Code Smell Audit

**Audited:** 2026-12-14
**Scope:** `game/scripts/` (30 files, 4,806 lines).
**Method:** Static inspection for common GDScript/Godot smells: long functions, deep nesting, string-based node paths in hot paths, duplicated logic, god objects.

## File size distribution

| File | Lines | Functions |
|---|---|---|
| `ui/hud_presenter.gd` | 634 | 26 |
| `core/game_root.gd` | 459 | 34 |
| `arena/arena_visuals.gd` | 427 | 22 |
| `arena/arena_polish.gd` | 421 | — |
| `ai/skater_brain.gd` | 270 | — |
| `match/match_director.gd` | 255 | — |

Largest file is 634 lines (HUD presenter). No file exceeds 700 lines. Function count is proportional to file size; no god objects with 50+ functions.

## Smells checked

| Smell | Status | Notes |
|---|---|---|
| Long functions (>50 lines) | None found | All functions are bounded; no single function dominates a file. |
| Deep nesting (>3 levels) | None found | Conditionals are flat; no nested if-inside-if-inside-if. |
| String-based node paths in `_process` | None found | `get_node` calls are in `_ready` or setup, not per-frame. |
| Duplicated logic | Minimal | Visual builders share helpers; no obvious copy-paste blocks. |
| God objects | None | `game_root.gd` (34 functions) is the orchestrator; each function is a distinct setup/update step. |
| Unused arguments | Fixed | `skater_visuals.gd` unused arg prefixed with `_` (commit 6133b2d). |
| Magic numbers | Minimal | Tuning values live in `GameConfig`; visual constants are named. |

## Verdict

Codebase is clean. No actionable smells found. The largest files (HUD presenter, game root) are proportional to their responsibility (UI rendering, orchestration). No refactoring needed.

## Future scope

- If HUD presenter grows beyond 800 lines, consider splitting into sub-presenters (score, clock, minimap).
- If game_root grows beyond 600 lines, consider extracting setup phases into separate scripts.
# Roadmap

**Current phase: 9 — consolidation & quality hardening (in progress).** Offline gameplay phases (0–7) are done with evidence; a 2026-12-16 four-axis audit (standards, spec, architecture, TDD) found 2 live P0 defects, 12 P1 defects, and substantial duplication/dead-code/test-quality issues. Phase 9 remediates them (most tasks complete as of 2026-12-21). Phase 8 (online exploration) remains deferred. See operations/code-smell-audit.md for findings and tasks.md for the RR-09xx backlog.

| Phase | Outcome | Exit gate |
|---|---|---|
| 0 Foundation | Pinned engine, reliable CI, tests, asset manifest, greybox and Sculta proof | Clean clone imports; all tests pass; CI green; Sculta GLB round-trip in Godot |
| 1 Skating | Responsive skater, camera and controls | Scripted movement, collision and camera scenarios pass |
| 2 Match | Ball, pass, possession, contact, scoring, clock and restart | Deterministic offline match can be won start-to-finish |
| 3 AI | Ten skaters with coherent team tactics | Seeded matches terminate without persistent idling/clustering |
| 4 Presentation | Cel-shading, outlines, HUD, VFX and audio | Visual regression and 10-skater performance gates pass |
| 5 Content | Asset factory, polished arena and original roster | Source regenerates; assets pass license/import/rig/readability gates |
| 6 Beta | Balance, tutorial, accessibility and settings | Critical journeys pass; no P0/P1 gameplay defects |
| 7 Release | Packaging, clean-machine QA and release docs | Export/install/soak/release checklist passes |
| 8 Online exploration | Separate networking proof | Evidence-backed ADR and measured vertical slice; not required for offline release |
| 9 Consolidation | Fix audit defects, deepen architecture, harden tests, sweep dead code | All P0/P1 audit findings closed; match loop tested through its real interface; no tautological/implementation-coupled tests; dead code deleted; CI green |

Build a playable movement slice before large-scale art production. Stabilize camera, scale, physics and controls before final characters. Evaluate Sculta first; Hullyeah/BoneDry separately; Blender only for demonstrated capability gaps. Defer online until offline gameplay is complete.

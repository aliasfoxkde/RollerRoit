# Roadmap

**Current phase: 7 — release candidate, complete.** All offline gameplay phases (0–7) are done with evidence. Phase 8 (online exploration) is deferred pending offline release stability. See status/current-state.md and tasks.md for detailed evidence.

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

Build a playable movement slice before large-scale art production. Stabilize camera, scale, physics and controls before final characters. Evaluate Sculta first; Hullyeah/BoneDry separately; Blender only for demonstrated capability gaps. Defer online until offline gameplay is complete.

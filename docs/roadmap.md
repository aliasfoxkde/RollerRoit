# Roadmap
| Phase | Outcome | Exit gate |
|---|---|---|
| 0 Bootstrap | Engine, docs, CI, tests reproducible | Clean clone imports/builds/tests headlessly |
| 1 Movement | Responsive skater in greybox | Scripted movement scenarios pass |
| 2 Match loop | Ball, possession, zone, score, clock, restart | Deterministic offline match passes |
| 3 5v5 AI | Ten skaters with team tactics | Seeded match completes without softlock |
| 4 Presentation | HUD, camera, cel shading, VFX/audio | Visual/performance gates pass |
| 5 Content alpha | One polished arena, ten distinct characters | Provenance and in-engine acceptance |
| 6 Gameplay beta | Balance, tutorial, accessibility, settings | Critical journeys pass repeatedly |
| 7 Release candidate | Packaging, crash handling, QA | Clean-machine release checklist |
| 8 Online exploration | Networking feasibility prototype | ADR + measured prototype; not assumed to ship |

Complete phase gates before expensive downstream content. Keep playable build after Phase 1. Parallelize only independent tasks. Defer online until offline play is compelling.

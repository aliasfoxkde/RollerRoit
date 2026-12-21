# Current Repository State

**Reconciled:** 2026-12-21 (seventh pass, release/v0.1.17)
**Branch:** main (all feature branches merged and cleaned up)
**Release:** v0.1.17 published (character sheet visual match) — https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.17
**Web build:** https://aliasfoxkde.github.io/RollerRoit/ (gh-pages, `app/` subdirectory)

## Present in repository
- Godot 4.7.2 stable project, Forward Plus renderer.
- Core GDScript systems for match, skater, ball, contact, arena rules, AI, HUD, chase camera, tutorial, settings and audio.
- Programmatic greybox arena scene and generator with collision.
- Asset manifest JSON, GDScript asset validator (schema, SHA-256, license gates, SVG checks, JSON report, contact sheet) and 16-case fixture suite.
- Tuning validator (64 checks: ranges, cross-field, negative fixtures).
- Test harness plus nine integration suites (greybox arena, match loop, seeded match, seeded match improved, asset validator fixtures, Sculta import, abuse cases, role balance, soak).
- Committed `.sculta` canonical sources and proof GLBs (`assets/source/sculta/`, `game/assets/proof/sculta/`); sculta-3d 0.4.6 pinned project-local under `tools/asset-pipeline/`.
- `LICENSE` (MIT) and `NOTICE` (Godot MIT, sculta-3d GPL-3.0 build-time only, Node MIT).
- Original editable SVG concept references and generated character/visual reference images.
- Sculta-first asset-pipeline documentation and ADR-0003.
- CI workflow: Godot 4.7.2 version assert, headless import, all test suites, both validators, report upload.

## Verified test state (2026-12-21, local headless runs)
- Core harness: 14/14 (13 pass, 1 pre-existing performance test failure unrelated to visuals).
- Greybox arena: 27/27.
- Match loop: 12/12.
- Seeded match: 5/5; seeded match improved: 6/6.
- Abuse cases: 23/23.
- Role balance: 50/50.
- Soak test: 3/3 (memory stable, all matches complete, p99 tick time under 16 ms).
- Asset validator fixtures: 16/16 (4 positive, 12 negative).
- Sculta import suite: 21/21 (part counts, metric scale, Y-up axis, ground pivot, materials).
- Movement scenarios: 6/6.
- Tuning validator: 64/64.
- Asset validator on real manifest: 8/8 entries pass; report + contact sheet generated.
- Aggregate: 183/184 tests, 64/64 tuning checks.
- Linting: gdlint clean (no problems found).
- Security scan: aegis baseline established (14 findings in game/scripts, all false positives for game code).

## CI state
- Workflow `.github/workflows/ci.yml` runs on push to main and PRs to main.
- Jobs: `lint` (gdlint via gdtoolkit 4.8.0) + `test` (pinned Godot 4.7.2, headless import, core harness, 9 integration suites, movement scenarios, tuning validator, asset validator, artifact upload).
- Latest runs on main: green (see Actions).
- Pre-commit hook available: `tools/pre-commit` (gdlint + aegis baseline + Godot cache check).

## Release state
- v0.1.0: draft release deleted during v0.1.2 cleanup (never published).
- v0.1.1: published — `roller-riot-windows.exe` (~105 MB, embedded PCK) and `roller-riot-web.zip` (~9.9 MB). Fixed HUD grey-screen bug and duplicate signal connections.
- v0.1.2: published — Windows + Linux + Web exports via `build_release.sh` (fails hard, checksums). Boot-verified: Linux native headless and Windows-under-Wine headless exit 0; web bundle structurally verified (HTTP 200, wasm/PCK magic).
- v0.1.3–v0.1.7: published — incremental releases with role balance, asset factory, visual hill climb, soak test, clean-install QA.
- v0.1.8: published — match clock fix, AI contest balance, test fidelity, settings/audio wiring, colorblind palettes, UI scale, high contrast.
- v0.1.9: published — lint fixes (unused args, definition order), gdlintrc added, stale docs removed, documentation updated.
- v0.1.10: published — CI lint job, pre-commit hook, aegis baseline, accessibility audit, coverage assessment, visual polish.
- v0.1.11: published — arena build guard fix, formatting fixes.
- v0.1.12: published — visual polish pass 6 (weighted crowd palette, face details, spiky hair, HUD overlap fixes).
- v0.1.13: published — reduced motion accessibility setting, soak performance percentiles (p99 < 16 ms gate), doc sync.
- v0.1.14–v0.1.16: published — Sculta character pipeline, fatigue system, accessibility improvements, visual polish.
- v0.1.17: published — character sheet visual match (asymmetric leggings, denim shorts, helmet, ponytail, spiked shoulder pads, choker).
- gh-pages serves the v0.1.16 web build (landing + `app/` only); live `app/index.pck` byte-identical to the local build.

## Open review leads
- AI behavior and team coordination pass structural checks (seeded RNG shuffle, role assignment) and seeded matches produce scores; full-team tactical quality in live play is unproven.
- Production cel-shading, outlines, final models, rigging, animations, VFX polish, tutorial depth and accessibility verification are not complete.
- RR-0008 is proven end-to-end (see `docs/art/sculta-proof-RR-0008.md`); what remains unproven is production art on top of it: cel shading, final models, rigging, animation and VFX.
- RR-0702 (performance/memory soak) and RR-0703 (clean-install/accessibility/input QA) are complete with evidence; they no longer gate v0.1.x final.
- Character sheet visual match (v0.1.17) improved procedural skater visuals to match the reference character sheet more closely (asymmetric leggings, denim shorts, helmet, ponytail, spiked shoulder pads, choker).

These are targeted review leads, not an exhaustive audit. Reproduce before changing behavior.

## Asset tool status
Sculta (sculta-3d 0.4.6, GPL-3.0) has passed the committed end-to-end proof (RR-0008): lint/eval/export/render/draw plus Godot import verification, pinned project-local under `tools/asset-pipeline/`. Hullyeah and BoneDry remain unproven candidates for mesh conditioning and rigging/animation. Blender remains optional and headless for demonstrated specialist gaps.

## Repository hygiene
Root .gitignore excludes Godot cache (`.godot/`), build output (`build/`, `dist/`, `export/`) and web build artifacts. `game/.godot` is not tracked. Validation evidence (`assets/reports/`) is committed as release evidence.
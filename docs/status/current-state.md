# Current Repository State

**Reconciled:** 2026-12-11
**Branch:** main (PR #1 `docs/greenfield-ai-production-blueprint` merged)
**Release:** v0.1.1 published — https://github.com/aliasfoxkde/RollerRoit/releases/tag/v0.1.1
**Web build:** https://aliasfoxkde.github.io/RollerRoit/ (gh-pages, `app/` subdirectory)

## Present in repository
- Godot 4.7.2 stable project, Forward Plus renderer.
- Core GDScript systems for match, skater, ball, contact, arena rules, AI, HUD, chase camera, tutorial, settings and audio.
- Programmatic greybox arena scene and generator with collision.
- Asset manifest JSON, GDScript asset validator (schema, SHA-256, license gates, SVG checks, JSON report, contact sheet) and 16-case fixture suite.
- Tuning validator (64 checks: ranges, cross-field, negative fixtures).
- Test harness plus five integration suites (greybox arena, match loop, seeded match, seeded match improved, asset validator fixtures).
- Original editable SVG concept references and generated character/visual reference images.
- Sculta-first asset-pipeline documentation and ADR-0003.
- CI workflow: Godot 4.7.2 version assert, headless import, all test suites, both validators, report upload.

## Verified test state (2026-12-11, local headless runs)
- Core harness: 13/13.
- Greybox arena: 27/27 (prior collision failures fixed: `set_config()` before tree entry now builds in `_ready()`).
- Match loop: 12/12.
- Seeded match: 5/5; seeded match improved: 6/6.
- Asset validator fixtures: 16/16 (4 positive, 12 negative).
- Tuning validator: 64/64.
- Asset validator on real manifest: 4/4 assets pass; report + contact sheet generated.
- Aggregate: 79/79 tests, 64/64 tuning checks.

## CI state
- Workflow `.github/workflows/ci.yml` runs on push to main/develop and PRs to main.
- Steps: pinned Godot 4.7.2 download + version assert, headless import, core harness, 5 integration suites, tuning validator, asset validator, artifact upload of `assets/reports/`.
- Latest runs on main: green (see Actions).

## Release state
- v0.1.0: draft release (release candidate).
- v0.1.1: published — `roller-riot-windows.exe` (~105 MB, embedded PCK) and `roller-riot-web.zip` (~9.9 MB). Fixed HUD grey-screen bug and duplicate signal connections.
- gh-pages serves the web build; pages deployment workflow green.

## Open review leads
- AI behavior and team coordination pass structural checks (seeded RNG shuffle, role assignment) but full-team tactical quality is unproven in live play.
- Production cel-shading, outlines, final models, rigging, animations, VFX polish, tutorial depth and accessibility verification are not complete.
- RR-0008 (Sculta-to-Godot round trip) remains unproven; no committed end-to-end asset pipeline proof yet.

These are targeted review leads, not an exhaustive audit. Reproduce before changing behavior.

## Asset tool status
Sculta v0.4.6 was the latest release observed on 2026-12-09. Verify the release and package names again. Its release metadata exposed forma-* archive names, so verify binary names rather than guessing. Hullyeah is a candidate conditioning tool; BoneDry a candidate rigging/animation tool. Blender remains optional and headless for demonstrated specialist gaps. None has passed the project's committed end-to-end proof yet.

## Repository hygiene
Root .gitignore excludes Godot cache (`.godot/`), build output (`build/`, `dist/`, `export/`) and web build artifacts. `game/.godot` is not tracked. Validation evidence (`assets/reports/`) is committed as release evidence.
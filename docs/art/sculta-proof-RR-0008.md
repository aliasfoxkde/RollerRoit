# RR-0008 Sculta-to-Godot Proof Evidence

**Date:** 2026-12-11
**Task:** RR-0008 (Phase 4, asset pipeline proof)
**Status:** complete — all acceptance checks observed locally.

## Toolchain (pinned, project-local)
- sculta-3d **0.4.6** (GPL-3.0-or-later), installed under `tools/asset-pipeline/node_modules/`
  via `npm install sculta-3d@0.4.6` (package.json pins the exact version; node_modules is
  gitignored and never redistributed).
- Node.js (system) as the toolchain runtime.
- Godot **4.7.2-stable** for in-engine import verification.

## Canonical sources (version-controlled)
- `assets/source/sculta/roller_skate.sculta` — multipart quad roller skate. Z-up, meters,
  watertight per-part solids, 10 named parts (boot, cuff, plate, axle_front, axle_rear,
  wheel_fl/fr/rl/rr, toe_stop). Wheels are `pipe` solids with bearing bores so axles pass
  through with clearance.
- `assets/source/sculta/character_proxy.sculta` — humanoid blockout, ~1.80 m tall, feet at
  z=0, 16 named parts (head, neck, torso, pelvis, upper_arm/forearm/hand/thigh/shin/foot
  L+R). Joint stacks adjusted so adjacent parts CONTACT without volumetric intersection.

## Pipeline commands (run from repo root)
```sh
S=tools/asset-pipeline/node_modules/.bin/sculta
$S lint --strict --critique assets/source/sculta/roller_skate.sculta      # 0 findings
$S lint --strict --critique assets/source/sculta/character_proxy.sculta   # 0 findings
$S eval --scene --strict --json assets/source/sculta/roller_skate.sculta  # observations
$S eval --scene --strict --json assets/source/sculta/character_proxy.sculta
$S export --scene assets/source/sculta/roller_skate.sculta   --out assets/proof/sculta/roller_skate.glb
$S export --scene assets/source/sculta/character_proxy.sculta --out assets/proof/sculta/character_proxy.glb
$S render assets/proof/sculta/roller_skate.glb   --out assets/proof/sculta/roller_skate_preview.png
$S render assets/proof/sculta/character_proxy.glb --out assets/proof/sculta/character_proxy_preview.png
$S draw  assets/source/sculta/roller_skate.sculta   --out assets/proof/sculta/roller_skate_blueprint.svg
$S draw  assets/source/sculta/character_proxy.sculta --out assets/proof/sculta/character_proxy_blueprint.svg
```

## Measured metrics (2026-12-11, this machine)
| Asset | Lint | Eval exit | Wall time | Peak RSS (children) | Parts |
|---|---|---|---|---|---|
| roller_skate | 0 findings | 0 | 0.21 s | 92 MB | 10 |
| character_proxy | 0 findings | 0 | 0.21 s | 98 MB | 16 |

Wall time measured with bash `time` around the CLI process; peak RSS via Python
`resource.getrusage(RUSAGE_CHILDREN).ru_maxrss` (includes node + WASM baseline).

## In-engine import verification (Godot 4.7.2 headless)
GLB copies live in `game/assets/proof/sculta/` so the project can import them via `res://`.
Permanent integration test: `game/tests/integration/test_sculta_import.tscn` (wired into CI).

Result: **21/21 passed**, exit 0.

| Check | roller_skate | character_proxy |
|---|---|---|
| Part count | 10/10 named parts | 16/16 named parts |
| Root rotation | identity quaternion | identity quaternion |
| AABB size (m) | 0.12 × 0.27 × 0.311 | 0.52 × 1.80 × 0.26 |
| Ground pivot | min.y = 0.0 | min.y = 0.0 |
| Materials | wheel, axle, plate, boot, cuff, rubber | skin, suit, suit_dark, boot |

Axis finding: Sculta authors Z-up; the glTF export converts to the glTF-standard Y-up;
Godot (Y-up) imports with identity root rotation and correct metric scale. No axis fix
needed on the Godot side.

## Artifacts
- In-engine: `game/assets/proof/sculta/roller_skate.glb`, `game/assets/proof/sculta/character_proxy.glb`
- Evidence: `assets/proof/sculta/*_preview.png` (orthographic renders), `assets/proof/sculta/*_blueprint.svg` (three-view)
- Manifest: 4 new entries in `assets/manifest.json` (2 sources `original`/wip, 2 GLBs `generated`/wip),
  license "MIT (project original)". Validator extended with the `sculta` type.
- `LICENSE` (MIT) and `NOTICE` (Godot MIT, sculta-3d GPL-3.0 build-time only, Node MIT) added.

## Limitations
- Proof-stage assets: verified through the pipeline and engine import, not yet used by
  gameplay scenes (RR-05xx roster work will consume them).
- Preview PNGs are tool renders for human review, not in-engine screenshots.
- The four early reference SVGs remain UNREVIEWED in the manifest pending rights
  confirmation; they are unrelated to this proof.
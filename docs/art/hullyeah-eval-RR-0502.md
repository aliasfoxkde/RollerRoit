# RR-0502 Hullyeah Evaluation

Date: 2026-12-13. Tool: `hullyeah-3d@0.4.0` (npm/WASM, pinned). Upstream: https://github.com/wrong-nebula/hullyeah

## Capability proof
- `inspect` on both Sculta proof GLBs: correct part/material enumeration, bounds, topology stats.
- `eval --strict --load <glb> | decompose(max_hulls=N) | physics(density=1000.0)`:
  - roller_skate.glb → 10 convex hulls (max 31 verts), mass 3.99 kg, stable, tip 22.6°.
  - character_proxy.glb → 16 hulls (max 32 verts), mass 69.5 kg, stable, tip 4.6°.
- Strict mode + auto-rollback verified (bad op → ROLLBACK, nonzero error).

## Findings
- WASM build cannot `load()` from filesystem; must use `--load` flag or `loadMesh()` bytes.
- `physics(density=auto)` is not accepted in WASM eval; numeric density required.
- `decompose` produces per-part hulls when parts are already separated (CoACD-style).
- UV atlas, LOD, decimate, remesh, bake_maps available but not yet exercised on game assets.

## Verdict
**Capable and useful** for convex collision hull generation and mesh conditioning. Pin `hullyeah-3d@0.4.0` for CI use. Not a replacement for Sculta (geometry authoring) or BoneDry (rigging); complementary stage in the pipeline.

## License
GPL-3.0 tool; generated output (hull meshes, physics data) is data from original source geometry, licensed MIT as project original (same rationale as Sculta, ADR-0003 constraint).
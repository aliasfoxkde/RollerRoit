# Asset Pipeline

## Production strategy
Use a hybrid pipeline with **Sculta as the preferred headless procedural geometry producer**, not as a universal replacement for every DCC tool.

1. Original parametric geometry: Sculta-Pipe source and Sculta CLI/MCP.
2. Complex sculpting, bespoke topology, texture authoring/baking or unsupported operations: optional Blender specialist workflow.
3. AI concept art and image generation: exploration, decals, graffiti, texture source and design references; convert into validated runtime assets.
4. Licensed external assets: use selectively, normalize through the pipeline and record provenance.
5. Runtime acceptance: Godot import, materials, animation, collision, performance and visual review.

See [Sculta pipeline](sculta-pipeline.md) and [Art Bible](art-bible.md).

## Directories
- assets/source/sculta: canonical editable `.sculta` scripts and reusable parametric definitions.
- assets/source/blender: optional editable `.blend` files for specialist work only.
- assets/source/concept-art: approved visual source/reference.
- assets/source/textures: editable texture sources.
- assets/generated: reproducible intermediate exports.
- assets/game: Godot-ready runtime assets.
- assets/reference: inspiration/internal reference; never ship accidentally.
- assets/manifests: machine-readable provenance, tool versions and asset metadata.
- assets/reports: inspection, validation, renders and contact sheets.
- assets/placeholders: temporary assets with explicit replacement tasks.

## Standard workflow
Brief/spec → concept/reference → source script or specialist source → generation → geometry validation → conditioning/UV/LOD/collision as needed → GLB export → Godot import → in-engine material/animation/collision/performance validation → acceptance.

## Required manifest
Record stable asset ID, source path, source hash, generator/tool version, parameters/seed, output paths and hashes, units/scale, axis convention, material/texture dependencies, polygon/texture budgets, provenance, author/source URL, license and attribution, validation results, Godot import result, owner task ID and status.

## Naming and acceptance
Use lowercase kebab-case semantic names. Character sheets: one character/file, neutral background, consistent camera/scale, labeled front/side/back/three-quarter views; collages supplement but do not replace individual sheets. 3D assets require correct scale/axes, named parts/materials, appropriate pivots, normals, UVs, collision representation, documented skeleton/animation compatibility and LODs where appropriate.

Acceptance requires source, provenance/license, dimensions/scale, successful import, art-bible fit, correct in-engine render, gameplay readability and measured performance. Sculta geometry lint is necessary where applicable, never sufficient for final acceptance. Current SVGs are original editable design references, not final character art or runtime models.

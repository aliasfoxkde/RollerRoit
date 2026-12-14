# RR-0504 Blender Fallback Evaluation

Date: 2026-12-13.

## Status
Blender is **not installed** on the build machine and is not required for the current asset pipeline.

## Assessment
Per ADR-0003 and `docs/art/asset-pipeline.md`, Blender is an **optional specialist workflow** for:
- Complex organic sculpting and retopology.
- Bespoke texture authoring and baking.
- Operations unsupported by Sculta's polyhedral kernel.

The current Roller Riot art direction (cel-shaded, angular, stylized silhouettes) is well-served by:
- **Sculta** for procedural hard-surface geometry (skates, armor, props).
- **BoneDry** for rigid-part rigging and procedural animation.
- **Hullyeah** for mesh conditioning and convex collision hulls.

## Decision
**Defer Blender installation** until a concrete asset requirement exceeds Sculta/BoneDry capabilities. No evidence of such a requirement exists in the current roadmap.

If Blender becomes necessary:
1. Install via system package manager or portable binary to `/nas/Temp/tools/blender/`.
2. Validate headless export pipeline (`.blend` → GLB → Godot).
3. Document the specific capability gap that required Blender.

## Verdict
**Not a blocker.** The Sculta-first pipeline (ADR-0003) is sufficient for current asset needs. Blender remains an optional escalation path, not a default dependency.
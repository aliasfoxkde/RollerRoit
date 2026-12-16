# Visual Regression CI Gate

**Status:** Planned  
**Date:** 2026-12-16

## Overview
Automated visual regression testing to catch unintended UI/visual changes in pull requests.

## Trigger
Runs on PRs that modify:
- `game/scripts/arena/**` (arena visuals, polish)
- `game/scripts/ui/**` (HUD, key remap UI)
- `game/scripts/core/vfx_director.gd` (VFX)
- `game/scripts/core/toon_materials.gd` (toon shading)
- `game/shaders/**` (shaders)

## Workflow
1. **Baseline capture:** Capture screenshots of key scenes (arena, HUD, menus).
2. **Comparison:** Compare PR screenshots to baseline.
3. **Diff report:** Upload visual diff artifacts on failure.

## Implementation Plan
1. Create `tools/visual_shot.tscn` scene that captures screenshots.
2. Create `tools/visual_compare.tscn` scene that compares images.
3. Store baselines in `assets/reports/visual-baseline/`.
4. Upload diffs to `assets/reports/visual-diff/` on failure.

## Current Status
- ✅ Workflow file created (`.github/workflows/visual-regression.yml`).
- ⚠️ Screenshot capture script not implemented (TODO).
- ⚠️ Comparison script not implemented (TODO).

## Next Steps
1. Implement screenshot capture using Godot's `get_viewport_texture()` API.
2. Implement image comparison using pixel diff (e.g., `Image.diff()`).
3. Test workflow on a PR with visual changes.
4. Document baseline update process.

## References
- Godot Viewport: https://docs.godotengine.org/en/stable/classes/class_viewport.html
- Godot Image: https://docs.godotengine.org/en/stable/classes/class_image.html

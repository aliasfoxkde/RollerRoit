# Visual Regression CI Gate

**Status:** Implemented  
**Date:** 2026-12-17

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

## Implementation
1. `tools/visual_regression.gd` — capture and compare modes.
2. Baselines stored in `assets/reports/visual-baseline/`.
3. Diffs uploaded to `assets/reports/visual-diff/` on failure.
4. Downscaled to 480x270 for fast comparison; full-res diff image for review.

## Usage
```bash
# Capture baselines (run once, commit to repo)
xvfb-run -a godot --path game tools/visual_regression.tscn -- capture

# Compare against baselines (CI gate)
xvfb-run -a godot --path game tools/visual_regression.tscn -- compare [threshold_pct]
```

## Current Status
- ✅ Workflow file created (`.github/workflows/visual-regression.yml`).
- ✅ Screenshot capture implemented (`tools/visual_regression.gd`).
- ✅ Comparison implemented with pixel diff.
- ✅ Baselines captured and committed.

## References
- Godot Viewport: https://docs.godotengine.org/en/stable/classes/class_viewport.html
- Godot Image: https://docs.godotengine.org/en/stable/classes/class_image.html

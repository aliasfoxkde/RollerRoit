# Roller Riot v0.1.15 Release Notes

**Release Date:** 2026-12-17  
**Previous Release:** v0.1.14

## Summary
Dynamic joystick controls, full remap UI with persistence, visual regression testing, and pause menu.

## Changes

### Input & Controls
- **Dynamic joystick detection:** InputManager detects joypads at startup and on hotplug.
- **Full remap UI:** Keyboard, mouse, and joystick (buttons + axes) support.
- **Multiple bindings:** Add multiple bindings per action (e.g., keyboard + joystick).
- **Persistence:** Keybinds saved to `user://keybinds.cfg` via SettingsManager.
- **Analog movement:** PlayerInput uses `Input.get_vector()` for smooth joystick input.
- **Pause menu:** Press Esc/Start to pause; controls menu accessible from pause.

### Visual Regression
- **Capture tool:** `tools/visual_regression.gd` captures screenshots at fixed offsets.
- **Comparison tool:** Pixel diff with 0.5% threshold; downscaled for speed.
- **Baselines:** Committed to `assets/reports/visual-baseline/`.
- **CI workflow:** Runs on PRs modifying arena/UI/VFX/shader files.

### Documentation
- Updated `docs/visual-regression-ci.md` with implementation details.
- Updated `docs/key-remapping.md` with persistence and features.

## Verification
- All 158 integration tests pass.
- gdlint clean, aegis clean.
- Visual regression baselines captured and verified.

## Full Changelog
https://github.com/aliasfoxkde/RollerRoit/compare/v0.1.14...v0.1.15
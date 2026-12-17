# Key Remapping UI

**Status:** Implemented  
**Date:** 2026-12-16

## Overview
Players can customize keyboard and controller bindings for all input actions.

## Input Actions
- `move_forward` (default: W)
- `move_back` (default: S)
- `move_left` (default: A)
- `move_right` (default: D)
- `power_push` (default: Q / L1)
- `quick_pass` (default: E / R1)
- `trick` (default: Space / A)
- `boost` (default: Shift / X)
- `switch_player` (default: Tab / LB)
- `pause` (default: Esc / Start)

## Usage
1. Open Settings menu.
2. Click "Key Bindings" tab.
3. Click action button to remap.
4. Press new key or button.
5. Binding saved immediately.

## Implementation
- `game/scripts/ui/key_remap_ui.gd`: UI component.
- `game/scripts/ui/key_remap_ui.tscn`: Scene.
- Uses Godot's `InputMap` API for runtime remapping.
- Supports keyboard (physical keycodes) and controller (button/axis).

## Persistence
Bindings are saved to `user://keybinds.cfg` via `SettingsManager.save_keybinds()`.
Loaded on startup via `SettingsManager.load_keybinds()`.

## Features
- Multiple bindings per action (keyboard + mouse + joystick).
- Joystick support: buttons and axes (left/right stick directions).
- Reset to defaults button.
- Right-click binding to remove.
- "+" button to add additional bindings.

## Accessibility
- Keyboard-only navigation supported.
- Clear visual feedback ("Press key...").
- No mouse required for remapping.

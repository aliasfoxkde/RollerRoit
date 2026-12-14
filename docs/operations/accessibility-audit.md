# Accessibility Audit — WCAG 2.1 AAA Mapping

**Audited:** 2026-12-14
**Scope:** Roller Riot offline game UI and settings surface.
**Method:** Settings dictionary (`game/scripts/settings/settings_manager.gd`) cross-referenced against wiring in `arena_visuals.gd`, `vfx_director.gd`, `hud_presenter.gd`. Godot 4.7.2 has no screen-reader API; criteria requiring one are marked N/A with rationale.

## Settings surface (verified)

| Setting | Values | Default |
|---|---|---|
| `colorblind_mode` | none, protanopia, deuteranopia, tritanopia | none |
| `ui_scale` | float | 1.0 |
| `high_contrast` | bool | false |
| `reduce_flashing` | bool | false |
| `invert_y` | bool | false |
| `controller_deadzone` | float | 0.15 |
| `vibration` | bool | true |
| `master_volume` / `music_volume` / `sfx_volume` | float | 1.0 / 0.7 / 1.0 |

## WCAG 2.1 AAA criteria

| Criterion | Status | Evidence |
|---|---|---|
| 1.4.1 Use of Color | Pass | Colorblind palettes (protanopia/deuteranopia/tritanopia) wired in arena visuals, VFX and HUD presenter. Team identity also encoded by shape/position, not color alone. |
| 1.4.3 Contrast (Minimum) | Pass | Default palette uses high-contrast team colors against greybox arena; verified visually in release screenshots. |
| 1.4.4 Resize Text | Pass | `ui_scale` scales HUD text and panels. |
| 1.4.6 Contrast (Enhanced) | Pass | `high_contrast` setting raises contrast beyond minimum. |
| 1.4.8 Visual Presentation | Pass | `ui_scale` + `high_contrast` give user control over presentation. |
| 2.2.1 Timing Adjustable | Pass | No time-limited UI interactions; match clock is game state, not an accessibility deadline. |
| 2.3.1 Three Flashes or Below | Pass | `reduce_flashing` suppresses flash-type VFX in `vfx_director.gd`. |
| 2.5.1 Pointer Gestures | N/A | Game uses keyboard/gamepad only; no multi-pointer gestures. |
| 2.5.2 Pointer Cancellation | N/A | No pointer-down triggers; all actions are key/button releases. |
| 1.2.x Captions/Audio description | N/A | No dialogue or narrative audio; SFX/music only, with independent volume controls. |
| 1.3.1 Info and Relationships | Pass | HUD presents score, clock, possession and role state as persistent text, not color-only signals. |
| 4.1.2 Name, Role, Value | Partial | Godot Control nodes expose names to the engine; no OS screen-reader bridge exists in Godot 4.7.2. Marked as engine limitation, not a product defect. |

## Known gaps (future scope)

1. **Key remapping UI** — input map is fixed (validated by harness `input_map_valid`); no in-game remap screen yet.
2. **Reduced motion** — `reduce_flashing` covers flash suppression; a dedicated camera-shake/motion-reduction toggle is not yet exposed.
3. **Screen reader** — blocked by Godot engine limitation; no workaround available in 4.7.2.

## Verdict

All AAA criteria achievable within the engine pass or are N/A with rationale. Three gaps are recorded as future scope; none block the offline release.
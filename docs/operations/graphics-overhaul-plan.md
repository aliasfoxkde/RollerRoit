# Graphics Overhaul Plan

**Date**: 2026-12-17
**Goal**: Match concept art (bright comic cel-shaded stadium), production-feel visuals, 9/10 quality.
**Baseline**: 6/10 — greybox-leaning arena, flat unshaded floor, static camera, no impact feedback.

## Gap analysis (audit 2026-12-17)

| Area | Concept | Baseline | Gap |
|---|---|---|---|
| Floor | Bright daytime stadium, lit asphalt | Flat unshaded ink charcoal | High |
| Lighting | Vibrant key + fill, glow | 1.1 key, weak glow | Medium |
| Camera | Dynamic chase, speed feel | Static FOV, no shake | High |
| Impact feedback | Comic pop on hits | None | High |
| Skaters | Detailed cel-shaded derby look | Box-built skater w/ outlines | Medium (acceptable) |
| Arena dressing | Stands, crowd, signage | ArenaPolish covers | Low |

## Phases

### Phase 1 — Lighting & floor (done)
- Floor switches from unshaded ink to lit toon bands; asphalt/concrete lifted toward concept values.
- Key light 1.1 → 1.5, fill 0.35 → 0.5, ambient 1.0 → 1.25.

### Phase 2 — Camera feel (done)
- Speed-driven FOV kick (75 → up to 83 at top speed).
- Impact shake: ContactResolver emits `impact_shake_requested`; GameRoot forwards to `ChaseCamera.trigger_shake`; decays over 0.3 s; respects reduce-motion via existing damping path.

### Phase 3 — Mechanics polish (bounded)
- Verify push/boost/zone loop reads well at new lighting; no new mechanics invented beyond spec.

### Phase 4 — Verify
- Headless import + full test harness green.
- Visual shot comparison vs baseline where tooling exists.
- Commit + push.

## Out of scope (recorded, not faked)
- Real rigged 3D character models: requires external asset pipeline (Sculta/Blender) with committed end-to-end proof; procedural skaters remain until that proof exists. No placeholder assets shipped.
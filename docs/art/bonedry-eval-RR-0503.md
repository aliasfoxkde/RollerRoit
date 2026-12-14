# RR-0503 BoneDry Evaluation

Date: 2026-12-13. Tool: `bonedry@0.2.0` native binary (GitHub Releases, installed to `/nas/Temp/tools/bonedry/`). Upstream: https://github.com/wrong-nebula/bonedry

## Capability proof
- `part_biped("hero") | biped_rig(...) | animate(...) | lint(...)`: 16 links, 15 joints, strict lint clean.
- Clips tested: `idle_breathe` (61 frames), `run_cycle` (13 frames), `walk_cycle` (15 frames), `swing_attack` (25 frames). All loop-closure residual 0.0 m.
- `rig_from_parts` on Sculta character_proxy.glb: 16 links extracted from named parts; works without `bind_skin` (parts are rigid links, not skinned mesh).
- Strict lint catches swept interpenetration on imported parts (expected for tight-fitting rigid body parts); non-strict mode exports successfully.
- Export formats: `.glb`, `.png` (contact sheet), `.godot.glb`, `.godot.tscn`, `.usda`, `.mjcf`, `.urdf`, `.puffer.py`.

## Findings
- BoneDry excels at **procedural rigging and animation** for rigid-body assemblies and biped presets.
- For skinned mesh characters (organic deformation), `bind_skin` requires the mesh to be an "assembly" — imported GLB parts are treated as rigid links, not skinned geometry. This is a limitation for organic character deformation.
- The `part_biped` preset produces a clean 16-bone rig suitable for game characters with rigid part animation.
- Cloth simulation (`cloth_cape`, `cloth_skirt`, `cloth_hair`) available for garment physics.
- RL policy export (`.puffer.py`) available for reinforcement learning workflows.

## Verdict
**Capable for rigid-body rigging and procedural animation.** Best suited for:
- Mechanical assemblies (vehicles, robots, props).
- Rigid-part characters (blocky/robotic style).
- Procedural animation clips (walk, run, attack, idle).

**Not suitable for** organic skinned mesh characters without additional skinning work. For Roller Riot's cel-shaded characters, the rigid-part approach aligns well with the art style (angular, stylized silhouettes).

## License
GPL-3.0 tool; generated output (rig data, animation clips) is data from original source, licensed MIT as project original (same rationale as Sculta/Hullyeah, ADR-0003 constraint).

## Integration path
1. Use `part_biped` or `rig_from_parts` on Sculta-generated character geometry.
2. Generate animation clips (idle, run, push, pass) via procedural presets.
3. Export `.godot.glb` for Godot import with animation tracks.
4. Validate in-engine with Godot's AnimationPlayer.
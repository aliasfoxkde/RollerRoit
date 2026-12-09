# Sculta Production Pipeline

## Purpose and status
Sculta is the preferred headless procedural geometry/modeling tool for Roller Riot. It is an external executable/tool, not a runtime game dependency and not a commitment to use it for every asset category.

Upstream: https://github.com/wrong-nebula/sculta
Docs hub: https://github.com/wrong-nebula/sculta/tree/main/docs
Agent setup: https://github.com/wrong-nebula/sculta/blob/main/docs/agent-setup.md
Agent skill: https://github.com/wrong-nebula/sculta/blob/main/SKILL.md
CLI/MCP and format reference: https://github.com/wrong-nebula/sculta/blob/main/docs/reference/language-and-formats.md
Architecture: https://github.com/wrong-nebula/sculta/blob/main/docs/explanation/architecture.md

Research reviewed 2026-12-09. Upstream docs at review time identify Sculta v0.4.6 in the language reference. Do not assume this remains latest; RR-0006 must verify current release, platform binaries, CLI schema and compatibility before pinning.

## What Sculta provides
- Pure-Rust polyhedral modeling kernel and declarative Sculta-Pipe/compact DSL.
- Native CLI, npm/WASM package and stdio MCP interface.
- Primitives, boolean operations, bevel/shell/subdivision, curves/lofts/sweeps, patterns, transforms, UV unwrap and decimation.
- Strict geometry invariants, transactional rollback, inspect/lint and pairwise contact diagnostics.
- GLB/glTF, OBJ, STL, STEP, 3MF, SVG and PNG export; optional Blender bridge for .blend export.
- CPU studio previews and dimensioned SVG blueprints.

The MCP interface is intentionally small: eval, inspect, tx and export. Prefer batched declarative evaluations and fused outputs over repeated one-operation tool calls. Use CLI scripts for reproducible CI and build pipelines; MCP is optional for interactive agent iteration.

## Important limitations and boundaries
Sculta is a polyhedral geometry authoring/conditioning system, not a complete DCC suite or game engine. Do not assume it provides:
- Character sculpting/retopology workflows equivalent to a full DCC.
- Full PBR texture painting, image authoring or texture-baking pipeline.
- Production skeletal rig authoring, skin weights, facial rigs or animation clip authoring.
- Game-engine shader authoring or runtime cel-shading.
- Godot scene composition, gameplay collision tuning or final lighting/camera validation.

GLB export documents PBR material factors and optional generated UVs; validate actual material, texture, node, transform and UV round-trips in Godot. Sculta's own PNG renderer is a fast geometry preview, not a substitute for the game's Godot renderer. The optional .blend export uses a local Blender bridge; do not make it a dependency of the default workflow.

## Preferred invocation
Use the native release CLI when already available and verified. Otherwise, if Node.js 18+ and npm/npx are present, use the documented zero-install npm/WASM CLI. Avoid global installation. Pin exact version in project tooling/lock metadata and CI; never float latest in reproducible builds.

Examples (confirm current syntax with `sculta --help` and `sculta spec`):
```sh
sculta --version
sculta spec
sculta eval --strict --critique --scene \
  --out assets/generated/example.glb \
  --render assets/reports/example.png \
  --draw assets/reports/example.svg assets/source/sculta/example.sculta
sculta lint --json assets/source/sculta/example.sculta
sculta inspect assets/generated/example.glb
```
For npm fallback use the matching pinned `npx -y sculta-3d@<version>` invocation after confirming published package syntax. Do not copy setup commands blindly from old docs.

Coordinate rules: Sculta uses right-handed Z-up internally; GLB export converts to glTF Y-up. Default unit is meters unless explicitly overridden. Always set units deliberately, export multi-part scenes explicitly (`--scene`), name parts semantically and validate transforms/pivots in Godot.

## Agent workflow
1. Read current upstream docs and `sculta spec`; load only advanced topics needed.
2. Inspect available binary/runtime without changing system configuration.
3. Verify version and supported host architecture.
4. Create a small parametric source script; batch related geometry in one evaluation.
5. Run strict evaluation; never disable strictness to bypass invalid geometry.
6. Inspect invariants, bounds, units, parts, clearances and lint/contact graph.
7. Generate preview and GLB in one invocation where possible.
8. Run independent mesh checks and Godot import smoke test.
9. Compare actual in-engine appearance to art bible and gameplay-scale readability.
10. Record tool version, command, source/output hashes, logs and evidence in manifest.
11. Regenerate from source; never hand-edit generated outputs as canonical source.

Do not pollute the repository with setup smoke tests. Use a temporary directory for toolchain verification and delete only files created by the task.

## Where Sculta fits
Strong candidates: arena modules, barriers, skate hardware, wheels, pads, helmets, protective gear, balls, goal/score-zone structures, signage bases, modular props, collision primitives and repeatable environment geometry.

Use with care: stylized organic character bodies, hair, cloth, expressive faces, detailed hands and complex deforming surfaces. Prototype one representative asset before scaling.

Optional ecosystem tools to evaluate independently:
- Hullyeah: mesh conditioning, remeshing, decimation, UV/texture baking, LOD and collision hull generation. https://github.com/wrong-nebula/hullyeah
- BoneDry: procedural rigging, kinematics and animation. https://github.com/wrong-nebula/bonedry
- Jolteon: offline/studio rendering. Not a substitute for Godot runtime rendering.
- Goal planner: cross-tool dependency planning. Adopt only if its complexity is justified after individual CLI pipelines are proven.

These are separate projects with separate capabilities, versions and licenses. Do not assume Sculta automatically includes them or that integration is production-ready.

## Blender fallback policy
Blender is optional and specialist-only:
- Use when Sculta lacks a required operation or quality is inadequate.
- Use for advanced organic sculpting, manual topology repair, texture painting/baking, custom rigging/animation or import/export edge cases until another verified tool handles them.
- Keep any Blender automation headless and scriptable; GUI use is not a required production step.
- Blender must not become a mandatory dependency merely because Sculta offers optional .blend export.
- Record why the fallback was needed and whether the capability gap should be revisited.

## Licensing
Sculta's repository identifies GPL-3.0. Treat Sculta as an external development tool; do not copy/link its implementation into Roller Riot. Verify the license and terms of every tool and acquired asset before distribution. Do not infer the licensing status of generated outputs from the tool license; document the legal basis and seek review where distribution rights are unclear. Generated assets must not include copied third-party models, logos or protected game IP.

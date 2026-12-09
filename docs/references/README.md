# Research and References
Research informs decisions but is not authority until adopted. Record date, exact upstream revision/version, source URL, findings, applicability, limitations and confidence.

## Sculta headless asset tooling (reviewed 2026-12-09)
- Repository: https://github.com/wrong-nebula/sculta
- Docs hub: https://github.com/wrong-nebula/sculta/tree/main/docs
- Agent setup: https://github.com/wrong-nebula/sculta/blob/main/docs/agent-setup.md
- Agent skill: https://github.com/wrong-nebula/sculta/blob/main/SKILL.md
- Architecture: https://github.com/wrong-nebula/sculta/blob/main/docs/explanation/architecture.md
- Language/formats: https://github.com/wrong-nebula/sculta/blob/main/docs/reference/language-and-formats.md
- Goal planner: https://github.com/wrong-nebula/sculta/tree/main/examples/goal-planner
- Findings: pure-Rust headless polyhedral modeling; Sculta-Pipe and compact DSL; CLI, WASM/npm and four-tool MCP; strict watertightness/manifold invariants; transactional rollback; geometry inspection/lint; CPU PNG and SVG previews; GLB/OBJ/STL/STEP/3MF outputs. Upstream publishes Blender comparisons; treat all performance/token claims as upstream-reported until reproduced on Roller Riot's target machines.
- Limits: not a complete DCC; do not assume production sculpting, texture authoring/baking, skinning, character rigging/animation or Godot rendering. GLB material/UV/axis/unit behavior needs in-engine verification. Optional .blend export uses local Blender bridge.
- Licensing: Sculta repository states GPL-3.0. Keep it an external tool; do not copy/link source. Separately verify distribution rights for tools and generated outputs; do not infer output license.
- Decision: proposed Sculta-first procedural geometry with optional Blender specialist fallback; see ADR-0003 and docs/art/sculta-pipeline.md.

## Related ecosystem candidates (not yet adopted)
- Hullyeah: https://github.com/wrong-nebula/hullyeah — mesh conditioning, decimation, UV/texture baking, LOD and collision-hull workflows. Evaluate only after Sculta GLB import works.
- BoneDry: https://github.com/wrong-nebula/bonedry — headless rigging, kinematics and procedural animation. Potentially relevant for character pipeline; independently validate skeletal export and Godot compatibility before adoption.
- Goal planner: https://github.com/wrong-nebula/sculta/tree/main/examples/goal-planner — orchestration across Sculta/Hullyeah/BoneDry/Jolteon. Defer until individual tool stages are proven.
- Jolteon: optional studio lighting/rendering candidate; not the runtime renderer.

## User-provided skill libraries reviewed
- Cursor pstack: https://github.com/cursor/plugins/tree/main/pstack/skills/ — reversible autonomy, verifiable work units, context discipline, proof-oriented completion, selective TDD.
- Matt Pocock: https://github.com/mattpocock/skills/tree/main/skills/engineering — spec-to-task graphs, dependency-aware implementation, fresh-context implementers, behavior tests and review.
- T3 tstack: https://github.com/t3dotgg/tstack/tree/main/skills/ — full-send execution and autonomous loops.
- AStack: https://github.com/aliasfoxkde/AStack/tree/main/skills/ — execution-first decision stability, documentation structure, QA and repo hygiene.

Human approval steps are replaced by autonomous defaults for reversible work. Product direction, irreversible actions, secrets and safety controls are not delegated implicitly.

Before pinning engine versions/APIs, verify https://docs.godotengine.org/ and https://godotengine.org/download/archive/. Record date, version, source, findings, implications and confidence.

Reference screenshot defines direction: third-person chase view, dense urban stadium, graffiti signage, magenta-vs-lime teams, circular score zone, compact HUD, speed/boost and tactical minimap. Style/layout reference only; no copying third-party IP.

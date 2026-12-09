# ADR-0001: Godot 4.x
Status: proposed; RR-0001 must verify current stable version before acceptance.

Context: greenfield 3D game, autonomous local-LLM development, need editor, headless automation, exports and manageable scope.

Decision: provisional Godot 4.x, GDScript orchestration, modular typed rules. No native extensions before profiling proves need.

Alternatives: Unity/Unreal are capable but add licensing/tooling/complexity trade-offs. Custom Rust engine adds excessive engine scope. Bevy is viable but needs more bespoke editor/content pipeline.

Consequences: rapid iteration/open tooling over low-level control. Pin exact version/renderer after official verification.

Revisit on export/support blocker, measured performance failure after optimization, or inability to deliver stable outlines on target hardware.

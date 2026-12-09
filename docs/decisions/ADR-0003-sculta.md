# ADR-0003: Sculta-First Headless Geometry Pipeline

Status: proposed pending RR-0006 proof-of-capability.

## Context
The project is intended to be built by autonomous agents. A large GUI-centered DCC dependency and brittle per-operation scripting increase setup, token and resource costs. Sculta provides a compact Rust geometry kernel, declarative modeling language, CLI/MCP, strict mesh invariants, previews and GLB export.

## Decision
Adopt Sculta as the preferred headless procedural geometry authoring and validation tool. Canonical procedural source is versioned `.sculta` scripts and reusable parameter definitions. Runtime delivery is validated GLB/glTF imported into Godot.

Do not treat Sculta as a complete Blender replacement. Keep Blender optional for specialist organic modeling, texture authoring/baking, complex rigging/animation and cases where Sculta's feature set or visual quality is insufficient. Evaluate Hullyeah and BoneDry as separate optional pipeline stages only after independent proof-of-capability.

## Constraints
- No runtime dependency on Sculta in the shipped game.
- Pin tool versions; no unbounded latest downloads in CI.
- Strict geometry checks must remain enabled.
- Godot import and in-engine appearance are final acceptance.
- Do not require Blender for the default Sculta-to-GLB path.
- No copying or linking Sculta source into this repository.
- Review GPL-3.0 tool licensing separately from asset/output rights; do not assume generated output is GPL or automatically unrestricted.
- Native CLI is preferred for repeatable CI; pinned npm/WASM is fallback when available. MCP is optional and project-scoped; never silently edit global agent/IDE configuration.

## Consequences
Procedural hard-surface and modular assets can be generated quickly and reproducibly with compact source files. More complex organic, textured, rigged and animated assets may need additional tools. Toolchain capability must be demonstrated against actual game assets before production scale-up.

## Revisit
Revisit after RR-0006, on material/UV/GLB incompatibility, missing geometry operations, unacceptable character quality, platform/toolchain blocker or material licensing concern.

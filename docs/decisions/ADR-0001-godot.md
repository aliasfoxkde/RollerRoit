# ADR-0001: Godot 4.7.2 as Game Engine

Status: accepted for prototype and initial production baseline. Revisit only with evidence of material incompatibility or performance failure.

## Context
The 3D sports brawler is built by autonomous local LLM agents. It needs a scene editor, headless execution, deterministic test integration, cross-platform export and manageable complexity.

## Decision
Use Godot 4.7.2 stable, Forward Plus, GDScript orchestration. game/project.godot declares Godot 4.7 / Forward Plus; bootstrap report records 4.7.2.stable.official.ed1daf0bf. CI must assert the exact executable version.

Do not add native extensions or change engines until profiling or a verified blocker justifies it.

## Consequences
Fast iteration and open tooling are preferred. Export templates and supported target platforms remain to be proven.

## Revisit
Official export/support blocker, measured performance failure after representative optimization, or inability to deliver stable cel-shading/outlines.

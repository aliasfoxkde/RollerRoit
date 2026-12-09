# ADR-0002: Deterministic Local-First Simulation
Status: proposed.

Context: first complete game must work without server/network dependencies; AI agents need repeatable scenarios and regressions.

Decision: local match simulation, fixed-step rules, seeded AI, explicit state machines and event-driven presentation. Separate player commands from rules to preserve future networking seam.

Consequences: headless tests and replayable bugs become practical. Isolate nondeterministic physics. Multiplayer deferred.

Revisit only for validated online product requirement or evidence local boundaries prevent required play.

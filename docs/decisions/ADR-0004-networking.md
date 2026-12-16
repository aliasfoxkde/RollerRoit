# ADR-0004: Multiplayer Networking Architecture

Status: proposed. Research phase only; no implementation until RR-0802 proof exists.

## Context
Roller Riot is a 5v5 high-speed arena roller-derby sports brawler. The offline game is complete and stable. Phase 8 explores online multiplayer as an optional extension after the offline game ships.

Key constraints:
- 10 players in a fast-paced physics-driven arena (ball, skaters, contact resolution).
- Deterministic fixed-step simulation already exists for offline play and testing.
- Godot 4.7.2 with GDScript; no native extensions planned.
- Autonomous development; no dedicated networking infrastructure budget.

## Decision
**Authoritative server model with client-side prediction and lag compensation.**

### Architecture
- **Server-authoritative**: One server runs the full simulation (MatchDirector, SkaterController, BallController, ContactResolver, ArenaRules). Clients send inputs; server broadcasts state.
- **Client-side prediction**: Clients simulate locally with predicted inputs; server reconciles when authoritative state arrives.
- **Lag compensation**: Server rewinds simulation to client's perceived time for hit detection (push, catch, contact).
- **Tick rate**: 30 Hz simulation (matches offline fixed-step); 20 Hz state broadcast to reduce bandwidth.
- **Interpolation**: Clients interpolate remote skater positions between snapshots (100 ms buffer).

### Godot Integration
- **High-level multiplayer API**: Godot's `MultiplayerAPI` with `MultiplayerPeer` (ENet or WebRTC).
- **Custom serialization**: Godot's `PacketPeer` for binary state snapshots; `MultiplayerAPI.rpc()` for events (score, phase change, push).
- **Deterministic replay**: Server records input history for replay/desync debugging.

### Networking Model
```
Client (input) → Server (simulate) → Server (broadcast state) → Client (reconcile + interpolate)
```

### Bandwidth Budget
- State snapshot: ~500 bytes (10 skaters × 32 bytes + ball + metadata).
- 20 Hz × 500 bytes = 10 KB/s per client.
- 10 clients × 10 KB/s = 100 KB/s server upload.
- Acceptable for dedicated server; too high for P2P.

### Anti-Cheat
- Server validates all inputs (speed limits, action cooldowns, position bounds).
- Server rejects impossible states (e.g., skater teleporting across arena).
- No client-side authority; server is ground truth.

### Reconnection
- Server keeps last 30 seconds of state history.
- Reconnecting client requests snapshot + input history; simulates forward to current time.
- If desync detected, client resimulates from last known good state.

## Consequences
**Positive:**
- Deterministic simulation already exists; server reuses it.
- Client prediction hides latency for local player.
- Server authority prevents most cheats.
- Godot's high-level API reduces implementation complexity.

**Negative:**
- Requires dedicated server infrastructure (cost, ops).
- Lag compensation adds complexity (rewind buffer, input history).
- 30 Hz simulation may feel sluggish for competitive play (consider 60 Hz if bandwidth allows).
- P2P not viable for 10 players (bandwidth, NAT traversal, cheat resistance).

## Alternatives Considered
1. **P2P with host authority**: Rejected. 10 players × 10 KB/s = 100 KB/s per peer; NAT traversal unreliable; host advantage.
2. **Lockstep with rollback**: Rejected. Complex for physics-driven game; rollback buffer memory overhead.
3. **Client-server with no prediction**: Rejected. 100+ ms latency feels terrible for fast-paced arena.

## Revisit
- If dedicated server cost exceeds budget, explore relay services (e.g., Epic Online Services, Steam Networking).
- If 30 Hz feels sluggish, test 60 Hz simulation with delta compression.
- If anti-cheat bypasses found, add server-side validation for edge cases (e.g., push timing windows).

## Next Steps (RR-0802)
1. Implement minimal 2-client proof: one server, one client, ball movement only.
2. Measure latency, bandwidth, desync rate.
3. Add skater movement + input prediction.
4. Add contact resolution + lag compensation.
5. Test with 10 clients on simulated latency (clutch, netem).

## References
- Gaffer On Games: "1000 Players, 1 Server" (authoritative server model).
- Gabriel Gambetta: "Fast-Paced Multiplayer" (prediction, reconciliation, lag compensation).
- Godot docs: "High-level multiplayer API", "MultiplayerAPI", "PacketPeer".
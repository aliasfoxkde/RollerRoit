# Roller Riot — Product Truth

Captured 2026-12-12 from the committed design docs (`docs/vision.md`, `docs/controls.md`,
`docs/arena.md`, `docs/gameplay-systems.md`, `docs/roster.md`). This file records product
truth only; visual decisions live in `DESIGN.md`.

## What it is
Fast, aggressive 5v5 arena roller-derby sports brawler. Two teams skate, pass, shove,
screen and contest scoring zones in an underground-future sports spectacle. Offline
single-player match: one human-controlled skater, four AI teammates, five AI opponents.

## Pillars
1. Velocity with control: momentum, carving, drafting, boost, recovery.
2. Contact with consequence: pushes/checks/blocks change possession and space.
3. Team play wins: passing, screening, coordinated zone entry.
4. Readable spectacle: cel-shaded silhouettes, team colors, impact VFX, clean HUD.
5. Fast rounds: short matches, clear scoring, rapid restarts.

## Match loop
Lineup → countdown → kickoff → skate/contest → zone attack → uninterrupted three-second
hold → score/reset → kickoff → result. First to 5 or clock expiry; overtime on tie.

## Controls (provisional defaults; remapping required before release)
Steer WASD / left stick; camera-aim mouse / right stick; accelerate W / RT; brake S / LT;
power push Q or left mouse / LB; quick pass E or right mouse / RB; trick (hold) Space / Y;
boost Shift / A; switch player Tab / wheel; pause Esc / Menu.

## Arena
Compact enclosed oval/rounded-rectangle arena; symmetric; opposing score zones; center
kickoff and ball spawn; outer wall; team spawn lanes; readable markings and minimap.
Zone boundary uses shape, pattern, color and world-space label. Track surface stays
visually quiet; signage and crowd sit above eye level or outside play lanes.

## Success criteria
New players understand the objective; matches complete without softlock; movement and
actions feel intentional; AI supports rather than clusters; critical actions readable at
gameplay distance; ten-skater performance stable.

## Non-goals
Ranked matchmaking, accounts, progression economy, store, campaign, open world,
realistic injury simulation, destructible arena, dedicated servers, online multiplayer.
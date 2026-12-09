# Gameplay Systems

## Match loop
Lineup → countdown → kickoff → skate/contest → zone attack → uninterrupted three-second hold → score/reset → kickoff → result.

## Movement
Use an arcade skating controller, not raw rigid-body locomotion. Track planar velocity, facing, acceleration, lateral grip, drift, braking, boost and grounded state. Steering response varies with speed; carving changes heading with controlled slip; brake reduces speed/drift; boost is a short burst. Use collision queries and capped gameplay impulses. Camera/animation consume the same movement state.

## Ball and passing
States: Free, Carried(player), InFlight(from, target hint), Resetting. Pass target priority: explicit target, teammate in aim cone, then forward lane. Catch depends on proximity, facing and player state. AI interception considers trajectory and reaction budget. All transitions emit events.

## Contact
Power push requires range, facing, cooldown, recovery, hit confirmation and counterplay. Successful push can displace carrier, break zone control or open a lane. Blocking is positional. Avoid generic attack spam. No permanent knockouts.

## Boost/trick
Finite boost meter with deliberate recharge. Trick is a hold action with risk/reward; implement only after movement, contact and passing feel reliable.

## AI
Explicit states: Recover, FindBall, Carry, Pass, SupportCarrier, AttackZone, DefendZone, MarkOpponent, Intercept, Screen, RecoverFromHit. Team coordinator assigns one primary challenger, support lanes and defensive marks to prevent ten-player clustering. Seed decisions for reproducible tests. Difficulty changes reaction/prediction/tactics, not hidden speed bonuses.

## Events/telemetry
Match systems publish possession, pass, push, zone, score, timer and player-state events. HUD/VFX/audio subscribe; no gameplay state is mutated by presentation. Log seed, state transitions, pass outcomes, contact hits/misses, zone progress and simulation timing locally.

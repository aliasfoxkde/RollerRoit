# Match Rules
Initial rules are a game contract, not real-world roller-derby fidelity. Tunables live in centralized config.

## Match
Riot (magenta) vs Blitz (lime), five skaters each. First to five wins. Initial clock target 3:30, configurable; screenshot's 03:24 is a snapshot, not required duration. At expiry, higher score wins; tie enters short sudden-death overtime. After score: reset, return players to spawn lanes, center ball, kickoff.

## Scoring
Each attack direction has a marked score zone. Score by maintaining valid ball-carrier control inside it for three uninterrupted seconds. Leaving zone, losing possession, disabled/out-of-bounds state resets progress. One point per hold; prevent duplicate score. HUD shows progress and remaining hold time; never communicate only by color.

## Possession
Ball states: free, carried, pass-in-flight, reset. Carrier initiates pass/score. Completed pass transfers only on valid catch. Interceptions/deflections are explicit events. Match simulation owns possession.

## Contact
Power push is directional with cooldown and energy cost. Wind-up, active and recovery windows. Successful push may displace carrier, break zone control or open lane. No permanent knockouts; recovery is short. Out-of-bounds ball returns to safe restart.

## Centralized tunables
Target score, clock, overtime, hold duration, acceleration, top speed, turn response, drift, brake, boost, push range/cooldown, knockback, recovery, pass speed, catch radius and AI reaction delay.

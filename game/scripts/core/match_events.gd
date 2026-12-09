class_name MatchEvents
extends RefCounted
## Typed event signals for match state changes.
## Gameplay publishes; UI/VFX/audio subscribe.

signal possession_changed(player_id: int, new_state: BallState)
signal pass_initiated(from_id: int, to_id: int)
signal pass_completed(from_id: int, to_id: int)
signal pass_intercepted(interceptor_id: int)
signal push_landed(attacker_id: int, target_id: int)
signal push_missed(attacker_id: int)
signal zone_control_started(team: int, player_id: int)
signal zone_control_progress(team: int, progress: float)
signal zone_control_lost(team: int)
signal score_changed(team: int, new_score: int)
signal match_timer_updated(remaining: float)
signal match_phase_changed(new_phase: MatchPhase)
signal skater_state_changed(player_id: int, new_state: SkaterState)

enum BallState { FREE, CARRIED, IN_FLIGHT, RESETTING }
enum MatchPhase { KICKOFF, PLAYING, SCORE_PAUSE, OVERTIME, FINISHED }
enum SkaterState { IDLE, SKATING, PUSHING, RECOVERING, STUNNED }

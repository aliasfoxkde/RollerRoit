class_name TutorialSystem
extends Node
## Tutorial and onboarding system for new players.

signal tutorial_step_changed(step: TutorialStep)
signal tutorial_completed

enum TutorialStep { NONE, WELCOME, MOVEMENT, BALL_POSSESSION, PASSING, CONTACT, SCORING, COMPLETE }

const STEP_TEXT := {
	TutorialStep.WELCOME: "Welcome to Roller Riot! A fast-paced 5v5 roller derby brawler.",
	TutorialStep.MOVEMENT: "Use WASD to move, Shift to boost, S to brake.",
	TutorialStep.BALL_POSSESSION: "Skate over the ball to pick it up. Maintain possession!",
	TutorialStep.PASSING: "Press E to pass to your nearest teammate.",
	TutorialStep.CONTACT: "Press Q to push opponents and break their zone control.",
	TutorialStep.SCORING: "Hold the ball in your team's zone for 3 seconds to score!",
	TutorialStep.COMPLETE: "Tutorial complete! Good luck, skater!",
}

var current_step: TutorialStep = TutorialStep.NONE
var step_timer: float = 0.0
var tutorial_active: bool = false

func get_fatigue_tutorial_text() -> String:
	# Returns tutorial text for fatigue system.
	return "Fatigue builds as you move. Rest to recover and maintain peak performance."


func start_tutorial() -> void:
	tutorial_active = true
	current_step = TutorialStep.WELCOME
	step_timer = 0.0
	tutorial_step_changed.emit(current_step)


func _process(delta: float) -> void:
	if not tutorial_active:
		return

	step_timer += delta

	# Auto-advance after timeout (can be overridden by player actions)
	match current_step:
		TutorialStep.WELCOME:
			if step_timer > 3.0:
				_advance_step()
		TutorialStep.MOVEMENT:
			if step_timer > 5.0:
				_advance_step()
		TutorialStep.BALL_POSSESSION:
			if step_timer > 5.0:
				_advance_step()
		TutorialStep.PASSING:
			if step_timer > 5.0:
				_advance_step()
		TutorialStep.CONTACT:
			if step_timer > 5.0:
				_advance_step()
		TutorialStep.SCORING:
			if step_timer > 5.0:
				_advance_step()


func _advance_step() -> void:
	step_timer = 0.0
	match current_step:
		TutorialStep.WELCOME:
			current_step = TutorialStep.MOVEMENT
		TutorialStep.MOVEMENT:
			current_step = TutorialStep.BALL_POSSESSION
		TutorialStep.BALL_POSSESSION:
			current_step = TutorialStep.PASSING
		TutorialStep.PASSING:
			current_step = TutorialStep.CONTACT
		TutorialStep.CONTACT:
			current_step = TutorialStep.SCORING
		TutorialStep.SCORING:
			current_step = TutorialStep.COMPLETE
			tutorial_active = false
			tutorial_completed.emit()

	tutorial_step_changed.emit(current_step)


func get_step_text() -> String:
	return STEP_TEXT.get(current_step, "")


func is_tutorial_active() -> bool:
	return tutorial_active

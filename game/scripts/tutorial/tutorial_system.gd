class_name TutorialSystem
extends Node
## Tutorial and onboarding system for new players.

enum TutorialStep {
	NONE,
	WELCOME,
	MOVEMENT,
	BALL_POSSESSION,
	PASSING,
	CONTACT,
	SCORING,
	COMPLETE
}

var current_step: TutorialStep = TutorialStep.NONE
var step_timer: float = 0.0
var tutorial_active: bool = false

signal tutorial_step_changed(step: TutorialStep)
signal tutorial_completed()

func _ready() -> void:
	pass

func start_tutorial() -> void:
	tutorial_active = true
	current_step = TutorialStep.WELCOME
	step_timer = 0.0
	tutorial_step_changed.emit(current_step)

func skip_tutorial() -> void:
	tutorial_active = false
	current_step = TutorialStep.COMPLETE
	tutorial_completed.emit()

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
	match current_step:
		TutorialStep.WELCOME:
			return "Welcome to Roller Riot! A fast-paced 5v5 roller derby brawler."
		TutorialStep.MOVEMENT:
			return "Use WASD to move, Shift to boost, Space to brake."
		TutorialStep.BALL_POSSESSION:
			return "Skate over the ball to pick it up. Maintain possession!"
		TutorialStep.PASSING:
			return "Press Q to pass to your nearest teammate."
		TutorialStep.CONTACT:
			return "Press E to push opponents and break their zone control."
		TutorialStep.SCORING:
			return "Hold the ball in the enemy zone for 3 seconds to score!"
		TutorialStep.COMPLETE:
			return "Tutorial complete! Good luck, skater!"
		_:
			return ""

func is_tutorial_active() -> bool:
	return tutorial_active

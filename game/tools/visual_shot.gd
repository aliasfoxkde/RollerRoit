extends Node
## Throwaway: boots the match scene as a child, saves viewport screenshots.
func _ready() -> void:
	var match_scene: Node = load("res://scenes/match/match.tscn").instantiate()
	add_child(match_scene)
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rr_shot_countdown.png")
	await get_tree().create_timer(4.5).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/rr_shot_play.png")
	get_tree().quit()

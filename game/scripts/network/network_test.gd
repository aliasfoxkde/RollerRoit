extends Node
## RR-0802: Multiplayer proof test.
## Run server: godot --headless --path game res://scripts/network/network_test.tscn -- server
## Run client: godot --headless --path game res://scripts/network/network_test.tscn -- client 127.0.0.1

var network_manager: NetworkManager
var test_start_time := 0.0
var packets_received := 0
var last_position := Vector3.ZERO


func _ready() -> void:
	network_manager = NetworkManager.new()
	add_child(network_manager)
	network_manager.ball_state_updated.connect(_on_ball_state_updated)

	var args := OS.get_cmdline_user_args()
	if args.size() > 0 and args[0] == "server":
		network_manager.start_server()
		print("Test mode: SERVER")
	else:
		var address := "127.0.0.1"
		if args.size() > 1:
			address = args[1]
		network_manager.start_client(address)
		print("Test mode: CLIENT -> %s" % address)

	test_start_time = Time.get_ticks_msec() / 1000.0


func _on_ball_state_updated(pos: Vector3, vel: Vector3) -> void:
	packets_received += 1
	last_position = pos

	# Measure latency every 10 packets
	if packets_received % 10 == 0:
		var elapsed := Time.get_ticks_msec() / 1000.0 - test_start_time
		print("Packet %d at %.2fs, pos: %s, vel: %s" % [packets_received, elapsed, pos, vel])


func _process(_delta: float) -> void:
	# Auto-exit after 5 seconds
	if Time.get_ticks_msec() / 1000.0 - test_start_time > 5.0:
		print("Test complete. Packets received: %d" % packets_received)
		get_tree().quit()

class_name NetworkManager
extends Node
## Minimal multiplayer proof: server-authoritative ball movement.
## RR-0802: 2-client vertical slice to measure latency, bandwidth, desync.

signal client_connected(peer_id: int)
signal client_disconnected(peer_id: int)
signal ball_state_updated(position: Vector3, velocity: Vector3)

const TICK_RATE := 30
const BROADCAST_RATE := 20
const PORT := 7777
const MAX_PLAYERS := 2

var is_server := false
var ball_position := Vector3.ZERO
var ball_velocity := Vector3.ZERO
var _tick_timer := 0.0
var _broadcast_timer := 0.0
var _peer: MultiplayerPeer


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)


func start_server() -> void:
	is_server = true
	_peer = ENetMultiplayerPeer.new()
	var err: Error = _peer.create_server(PORT, MAX_PLAYERS)
	if err != OK:
		push_error("Failed to create server: %d" % err)
		return
	multiplayer.multiplayer_peer = _peer
	multiplayer.multiplayer_peer.refuse_new_connections = false
	print("Server started on port %d" % PORT)


func start_client(address: String) -> void:
	is_server = false
	_peer = ENetMultiplayerPeer.new()
	var err: Error = _peer.create_client(address, PORT)
	if err != OK:
		push_error("Failed to connect to %s: %d" % [address, err])
		return
	multiplayer.multiplayer_peer = _peer
	print("Client connecting to %s:%d" % [address, PORT])


func _on_peer_connected(peer_id: int) -> void:
	print("Peer connected: %d" % peer_id)
	client_connected.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	print("Peer disconnected: %d" % peer_id)
	client_disconnected.emit(peer_id)


func _process(delta: float) -> void:
	_tick_timer += delta
	_broadcast_timer += delta

	if _tick_timer >= 1.0 / TICK_RATE:
		_tick_timer = 0.0
		_simulate_tick()

	if _broadcast_timer >= 1.0 / BROADCAST_RATE:
		_broadcast_timer = 0.0
		_broadcast_state()


func _simulate_tick() -> void:
	if not is_server:
		return

	# Simple ball physics: apply velocity, bounce off walls
	ball_position += ball_velocity * (1.0 / TICK_RATE)

	# Bounce off arena bounds (60x90 arena, centered at origin)
	if abs(ball_position.x) > 30.0:
		ball_velocity.x = -ball_velocity.x
	if abs(ball_position.z) > 45.0:
		ball_velocity.z = -ball_velocity.z


func _broadcast_state() -> void:
	if not is_server:
		return

	# Broadcast ball state to all clients
	rpc("_receive_ball_state", ball_position, ball_velocity)


@rpc("any_peer", "call_remote", "reliable")
func _receive_ball_state(pos: Vector3, vel: Vector3) -> void:
	if is_server:
		return

	ball_position = pos
	ball_velocity = vel
	ball_state_updated.emit(ball_position, ball_velocity)


@rpc("any_peer", "call_remote", "reliable")
func request_ball_kick(direction: Vector3, force: float) -> void:
	if not is_server:
		return

	# Server validates and applies kick
	ball_velocity = direction.normalized() * force

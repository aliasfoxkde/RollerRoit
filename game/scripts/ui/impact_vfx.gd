class_name ImpactVFX
extends Node3D
## Visual effects for contact, scoring and ball events.

var particle_pool: Array[GPUParticles3D] = []
var active_particles: int = 0


func _ready() -> void:
	_create_particle_pool()


func _create_particle_pool() -> void:
	# Create pool of 30 particles for reuse with varied shapes.
	for i in range(30):
		var particles = GPUParticles3D.new()
		particles.amount = 25
		particles.lifetime = 0.6
		particles.one_shot = true
		particles.emitting = false

		var process_material = ParticleProcessMaterial.new()
		process_material.direction = Vector3(0, 1, 0)
		process_material.spread = 180.0
		process_material.initial_velocity_min = 3.0
		process_material.initial_velocity_max = 8.0
		process_material.gravity = Vector3(0, -12.0, 0)
		process_material.scale_min = 0.8
		process_material.scale_max = 1.5
		particles.process_material = process_material

		# Varied particle shapes for visual interest.
		var mesh: Mesh
		if i % 3 == 0:
			mesh = SphereMesh.new()
			(mesh as SphereMesh).radius = 0.08
			(mesh as SphereMesh).height = 0.16
		elif i % 3 == 1:
			mesh = BoxMesh.new()
			(mesh as BoxMesh).size = Vector3(0.1, 0.1, 0.1)
		else:
			mesh = CylinderMesh.new()
			(mesh as CylinderMesh).top_radius = 0.06
			(mesh as CylinderMesh).bottom_radius = 0.06
			(mesh as CylinderMesh).height = 0.12
		particles.draw_pass_1 = mesh

		add_child(particles)
		particle_pool.append(particles)


func emit_impact(position: Vector3, color: Color, intensity: float = 1.0) -> void:
	# Find available particle
	for particles in particle_pool:
		if not particles.emitting:
			particles.global_position = position
			particles.emitting = true

			# Scale burst speed and tint by intensity
			var process_mat = particles.process_material as ParticleProcessMaterial
			if process_mat:
				process_mat.color = color
				process_mat.initial_velocity_min = 2.0 * intensity
				process_mat.initial_velocity_max = 5.0 * intensity

			# Auto-hide after lifetime
			get_tree().create_timer(0.5).timeout.connect(func(): particles.emitting = false)
			break

func get_fatigue_impact_intensity(fatigue: float) -> float:
	# Returns fatigue impact intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)


func emit_pass_trail(start: Vector3, end: Vector3, color: Color) -> void:
	# Simple trail effect for passes
	var distance = start.distance_to(end)
	var steps = int(distance / 2.0)

	for i in range(steps):
		var t = float(i) / steps
		var pos = start.lerp(end, t)
		emit_impact(pos, color, 0.5)

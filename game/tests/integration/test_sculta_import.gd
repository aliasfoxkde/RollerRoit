extends Node
## RR-0008: Sculta-to-Godot import proof.
## Verifies the proof GLBs (exported from committed .sculta sources via
## sculta-3d 0.4.6) import with correct part counts, scale, axis orientation,
## ground pivot and materials. Measured baseline 2026-12-11:
##   roller_skate:   10 parts, aabb size (0.12, 0.27, 0.311), min.y 0.0
##   character_proxy: 16 parts, aabb size (0.52, 1.8, 0.26), min.y 0.0
## Sculta authors Z-up; glTF export converts to Y-up; Godot imports Y-up with
## identity root rotation. Tolerance 1 cm.

const SKATE_PATH := "res://assets/proof/sculta/roller_skate.glb"
const PROXY_PATH := "res://assets/proof/sculta/character_proxy.glb"
const TOL := 0.01

var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("=== Sculta Import Tests ===")
	_verify_skate()
	_verify_proxy()
	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _verify_skate() -> void:
	print("--- Roller Skate ---")
	var inst := _load_scene(SKATE_PATH)
	if inst == null:
		_assert_bool("skate_loads", false)
		return
	_assert_bool("skate_loads", true)
	_assert_eq("skate_part_count", inst.get_child_count(), 10)
	_assert_eq("skate_root_axis", inst.transform.basis.get_rotation_quaternion(), Quaternion())
	var aabb := _union_aabb(inst)
	_assert_vec3("skate_aabb_size", aabb.size, Vector3(0.12, 0.27, 0.311))
	_assert_eq("skate_ground_pivot", aabb.position.y, 0.0)
	var mats := _material_names(inst)
	for expected in ["wheel", "axle", "plate", "boot", "cuff", "rubber"]:
		_assert_bool("skate_mat_" + expected, expected in mats)
	inst.queue_free()


func _verify_proxy() -> void:
	print("--- Character Proxy ---")
	var inst := _load_scene(PROXY_PATH)
	if inst == null:
		_assert_bool("proxy_loads", false)
		return
	_assert_bool("proxy_loads", true)
	_assert_eq("proxy_part_count", inst.get_child_count(), 16)
	_assert_eq("proxy_root_axis", inst.transform.basis.get_rotation_quaternion(), Quaternion())
	var aabb := _union_aabb(inst)
	_assert_vec3("proxy_aabb_size", aabb.size, Vector3(0.52, 1.8, 0.26))
	_assert_eq("proxy_ground_pivot", aabb.position.y, 0.0)
	_assert_bool("proxy_y_is_up", aabb.size.y > aabb.size.x and aabb.size.y > aabb.size.z)
	var mats := _material_names(inst)
	for expected in ["skin", "suit", "suit_dark", "boot"]:
		_assert_bool("proxy_mat_" + expected, expected in mats)
	inst.queue_free()


func _load_scene(path: String) -> Node3D:
	var res: Resource = ResourceLoader.load(path)
	if res == null or not res.can_instantiate():
		return null
	var inst: Node = res.instantiate()
	if not (inst is Node3D):
		return null
	add_child(inst)
	return inst


func _union_aabb(root: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for c in root.get_children():
		if c is MeshInstance3D and c.mesh != null:
			var local: AABB = c.get_aabb()
			var gt: Transform3D = root.transform * c.transform
			var corners := [
				local.position,
				local.position + Vector3(local.size.x, 0, 0),
				local.position + Vector3(0, local.size.y, 0),
				local.position + Vector3(0, 0, local.size.z),
				local.position + Vector3(local.size.x, local.size.y, 0),
				local.position + Vector3(local.size.x, 0, local.size.z),
				local.position + Vector3(0, local.size.y, local.size.z),
				local.position + local.size,
			]
			for corner in corners:
				var wc: Vector3 = gt * corner
				if first:
					result = AABB(wc, Vector3.ZERO)
					first = false
				else:
					result = result.merge(AABB(wc, Vector3.ZERO))
	return result


func _material_names(root: Node3D) -> Dictionary:
	var mats := {}
	for c in root.get_children():
		if c is MeshInstance3D and c.mesh != null:
			for i in c.mesh.get_surface_count():
				var m: Material = c.mesh.surface_get_material(i)
				if m != null:
					mats[m.resource_name] = true
	return mats


func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("v %s" % test_name)
	else:
		tests_failed += 1
		print("x %s" % test_name)


func _assert_eq(test_name: String, actual, expected) -> void:
	if actual == expected:
		tests_passed += 1
		print("v %s" % test_name)
	else:
		tests_failed += 1
		print("x %s: expected %s, got %s" % [test_name, expected, actual])


func _assert_vec3(test_name: String, actual: Vector3, expected: Vector3) -> void:
	if (actual - expected).length() < TOL:
		tests_passed += 1
		print("v %s" % test_name)
	else:
		tests_failed += 1
		print("x %s: expected %s, got %s" % [test_name, expected, actual])
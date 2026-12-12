class_name AssetValidator
extends Node
## Asset pipeline validation and report generation.
##
## The schema checks ([method validate_manifest_dict], [method validate_asset_entry])
## are static and filesystem-free so fixture tests can exercise them directly.
## The scene validates the real `assets/` manifest (which lives at the repo root,
## a sibling of the `game/` project), hashes every declared file, checks SVG
## well-formedness, writes a JSON report and renders an SVG contact sheet.
## Exits non-zero when any check fails so it can gate CI.

const MANIFEST_NAME := "manifest.json"
const SOURCE_SUBDIR := "source"
const REPORTS_SUBDIR := "reports"

const REQUIRED_FIELDS := ["id", "path", "type", "provenance", "license", "status"]
const VALID_TYPES := [
	"svg", "png", "jpg", "jpeg", "webp", "tga",
	"ogg", "wav", "mp3",
	"ttf", "otf",
	"json", "tres", "gd", "txt", "glb", "gltf",
]
const VALID_PROVENANCE := ["original", "generated", "third_party", "purchased", "unknown"]
const VALID_STATUS := ["reference", "wip", "production", "deprecated"]
const SHEET_CELL := 192
const SHEET_COLS := 4
	
var failures: int = 0
var _manifest = null
var _asset_records: Array[Dictionary] = []
	

func _ready() -> void:
	print("=== Asset Pipeline Validation ===")
	var assets_dir := _assets_dir()
	_validate_manifest(assets_dir)
	_validate_svgs(assets_dir)
	_generate_report(assets_dir)
	_generate_contact_sheet(assets_dir)
	print("=== Validation Complete ===")
	if failures > 0:
		print("FAILED: %d error(s)" % failures)
		get_tree().quit(1)
	else:
		print("All asset checks passed")
		get_tree().quit(0)

func _validate_manifest() -> void:
	print("--- Manifest Validation ---")
	
	var file = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if not file:
		print("✗ Cannot open manifest: %s" % MANIFEST_PATH)
		return
	
	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_text)
	
	if parse_result != OK:
		print("✗ Manifest JSON parse error: %s" % json.get_error_message())
		return
	
	var manifest = json.data
	
	if not manifest.has("schema_version"):
		print("✗ Manifest missing schema_version")
		return
	
	if not manifest.has("assets"):
		errors.append("manifest missing assets array")
		return errors
	if not (manifest.assets is Array):
		errors.append("manifest.assets must be an array")
		return errors
	var seen_ids := {}
	for i in manifest.assets.size():
		var asset = manifest.assets[i]
		for e in validate_asset_entry(asset):
			errors.append("assets[%d]: %s" % [i, e])
		if asset is Dictionary and asset.get("id") is String:
			if seen_ids.has(asset.id):
				errors.append("assets[%d]: duplicate id '%s'" % [i, asset.id])
			else:
				seen_ids[asset.id] = true
	return errors
	
	print("✓ Manifest valid (schema %s, %d assets)" % [manifest.schema_version, manifest.assets.size()])
	
static func validate_asset_entry(asset) -> Array[String]:
	var errors: Array[String] = []
	if not (asset is Dictionary):
		errors.append("asset entry must be an object")
		return errors
	for field in REQUIRED_FIELDS:
		if not asset.has(field):
			errors.append("missing field '%s'" % field)
		elif not (asset[field] is String) or String(asset[field]).strip_edges() == "":
			errors.append("field '%s' must be a non-empty string" % field)
	if not errors.is_empty():
		return errors
	if not (asset.type in VALID_TYPES):
		errors.append("unknown type '%s'" % asset.type)
	if not (asset.provenance in VALID_PROVENANCE):
		errors.append("unknown provenance '%s'" % asset.provenance)
	if not (asset.status in VALID_STATUS):
		errors.append("unknown status '%s'" % asset.status)
	if asset.status == "production" and String(asset.license).contains("UNREVIEWED"):
		errors.append("production asset must not carry an UNREVIEWED license")
	return errors


# ---------------------------------------------------------------------------
# Filesystem validation (real manifest at repo root)
# ---------------------------------------------------------------------------
	
func _assets_dir() -> String:
	# res:// is the game/ project dir; assets/ lives at the repo root (sibling).
	var project_dir := ProjectSettings.globalize_path("res://")
	if project_dir.ends_with("/"):
		project_dir = project_dir.substr(0, project_dir.length() - 1)
	return project_dir.get_base_dir().path_join("assets")
	

func _validate_manifest(assets_dir: String) -> void:
	print("--- Manifest Validation ---")
	var manifest_path := assets_dir.path_join(MANIFEST_NAME)
	var file := FileAccess.open(manifest_path, FileAccess.READ)
	if not file:
		print("✗ Cannot open manifest: %s" % manifest_path)
		failures += 1
		return
	var json_text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(json_text) != OK:
		print("✗ Manifest JSON parse error: %s" % json.get_error_message())
		failures += 1
		return
	_manifest = json.data
	var errors := validate_manifest_dict(_manifest)
	if not errors.is_empty():
		for e in errors:
			print("✗ %s" % e)
		failures += errors.size()
		return
	var repo_root := assets_dir.get_base_dir()
	for asset in _manifest.assets:
		var asset_path := repo_root.path_join(String(asset.path))
		if not FileAccess.file_exists(asset_path):
			print("✗ Asset file not found: %s" % asset.path)
			failures += 1
			_asset_records.append({"id": asset.id, "path": asset.path, "sha256": null})
			continue
		var digest := _hash_file(asset_path)
		print("✓ %s: %s (%s) sha256:%s" % [asset.id, asset.path, asset.status, digest.substr(0, 12)])
		_asset_records.append({
			"id": asset.id,
			"path": asset.path,
			"type": asset.type,
			"status": asset.status,
			"provenance": asset.provenance,
			"sha256": digest,
		})
	

func _hash_file(path: String) -> String:
	var bytes := FileAccess.get_file_as_bytes(path)
	var ctx := HashingContext.new()
	if ctx.start(HashingContext.HASH_SHA256) != OK:
		return "error"
	ctx.update(bytes)
	var digest: PackedByteArray = ctx.finish()
	return digest.hex_encode()
func _validate_svgs(assets_dir: String) -> void:
	print("--- SVG Validation ---")
	
	var source_dir := assets_dir.path_join(SOURCE_SUBDIR)
	var dir := DirAccess.open(source_dir)
	if not dir:
		print("✗ Cannot open source directory: %s" % source_dir)
		failures += 1
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".svg"):
			_validate_svg_file(source_dir.path_join(file_name), file_name)
		file_name = dir.get_next()
	
	dir.list_dir_end()

func _validate_svg_file(file_name: String) -> void:
	var file_path = SOURCE_DIR.path_join(file_name)
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	if not file:
		print("✗ Cannot read SVG: %s" % file_name)
		failures += 1
		return
	
	var content = file.get_as_text()
	file.close()
	
	if not content.contains("<svg"):
		print("✗ %s: missing <svg> root element" % file_name)
		failures += 1
		return
	
	if not content.contains("</svg>"):
		print("✗ %s: missing </svg> closing tag" % file_name)
		failures += 1
		return
	
	if content.contains("http://") or content.contains("https://"):
		print("⚠ %s: contains external references (review for portability)" % file_name)
	
	print("✓ %s: well-formed SVG" % file_name)

func _generate_report(assets_dir: String) -> void:
	print("--- Validation Report ---")
	var reports_dir := assets_dir.path_join(REPORTS_SUBDIR)
	DirAccess.make_dir_recursive_absolute(reports_dir)
	var report := {
		"generated_utc": Time.get_datetime_string_from_system(true),
		"failures": failures,
		"asset_count": _asset_records.size(),
		"assets": _asset_records,
	}
	var out_path := reports_dir.path_join("validation_report.json")
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if not f:
		print("✗ Cannot write report: %s" % out_path)
		failures += 1
		return
	f.store_string(JSON.stringify(report, "\t"))
	f.close()
	print("✓ Report: %s" % out_path)
	
	
func _generate_contact_sheet(assets_dir: String) -> void:
	print("--- Contact Sheet ---")
	var source_dir := assets_dir.path_join(SOURCE_SUBDIR)
	var reports_dir := assets_dir.path_join(REPORTS_SUBDIR)
	DirAccess.make_dir_recursive_absolute(reports_dir)
	var out_path := reports_dir.path_join("contact_sheet.png")
	
	var svg_files: Array[String] = []
	var dir := DirAccess.open(source_dir)
	if dir:
		dir.list_dir_begin()
		var file_name := dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".svg"):
				svg_files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()

	if svg_files.is_empty():
		print("⚠ No SVG sources to render")
		return

	var rows := int(ceil(float(svg_files.size()) / SHEET_COLS))
	var sheet := Image.create(SHEET_COLS * SHEET_CELL, rows * SHEET_CELL, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.12, 0.12, 0.14, 1.0))

	var rendered := 0
	for idx in svg_files.size():
		var path := source_dir.path_join(svg_files[idx])
		var file := FileAccess.open(path, FileAccess.READ)
		if not file:
			continue
		var content := file.get_as_text()
		file.close()
		var img := Image.new()
		if img.load_svg_from_string(content, 1.0) != OK:
			print("⚠ Could not render %s" % svg_files[idx])
			continue
		var w := img.get_width()
		var h := img.get_height()
		if w <= 0 or h <= 0:
			continue
		var fit_scale: float = min(float(SHEET_CELL) / w, float(SHEET_CELL) / h)
		var nw: int = maxi(1, int(w * fit_scale))
		var nh: int = maxi(1, int(h * fit_scale))
		img.resize(nw, nh, Image.INTERPOLATE_BILINEAR)
		var x: int = (idx % SHEET_COLS) * SHEET_CELL + int(float(SHEET_CELL - nw) / 2.0)
		var y: int = int(float(idx) / SHEET_COLS) * SHEET_CELL + int(float(SHEET_CELL - nh) / 2.0)
		sheet.blit_rect(img, Rect2i(0, 0, nw, nh), Vector2i(x, y))
		rendered += 1

	if sheet.save_png(out_path) == OK:
		print("✓ Contact sheet: %d/%d SVGs -> %s" % [rendered, svg_files.size(), out_path])
	else:
		print("✗ Failed to save contact sheet")
		failures += 1
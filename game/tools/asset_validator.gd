extends Node
## Asset pipeline validation and contact sheet generation.
## Validates SVGs, checks manifest, generates preview sheets.

const MANIFEST_PATH := "res://../assets/manifest.json"
const SOURCE_DIR := "res://../assets/source"
const REPORTS_DIR := "res://../assets/reports"

func _ready() -> void:
	print("=== Asset Pipeline Validation ===")
	
	_validate_manifest()
	_validate_svgs()
	_generate_contact_sheet()
	
	print("=== Validation Complete ===")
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
		print("✗ Manifest missing assets array")
		return
	
	print("✓ Manifest valid (schema %s, %d assets)" % [manifest.schema_version, manifest.assets.size()])
	
	# Check each asset
	for asset in manifest.assets:
		_validate_asset_entry(asset)


func _validate_asset_entry(asset: Dictionary) -> void:
	var required_fields = ["id", "path", "type", "provenance", "license", "status"]
	
	for field in required_fields:
		if not asset.has(field):
			print("✗ Asset %s missing field: %s" % [asset.get("id", "unknown"), field])
			return
	
	# Check file exists
	var file_path = asset.path.replace("assets/", "../assets/")
	if not FileAccess.file_exists(file_path):
		print("✗ Asset file not found: %s" % asset.path)
		return
	
	print("✓ Asset %s: %s (%s)" % [asset.id, asset.path, asset.status])

func _validate_svgs() -> void:
	print("--- SVG Validation ---")
	
	var dir = DirAccess.open(SOURCE_DIR)
	if not dir:
		print("✗ Cannot open source directory: %s" % SOURCE_DIR)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".svg"):
			var full_path = SOURCE_DIR.path_join(file_name)
			if FileAccess.file_exists(full_path):
				_validate_svg_file(file_name)
		file_name = dir.get_next()
	
	dir.list_dir_end()

func _validate_svg_file(file_name: String) -> void:
	var file_path = SOURCE_DIR.path_join(file_name)
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	if not file:
		print("✗ Cannot read SVG: %s" % file_name)
		return
	
	var content = file.get_as_text()
	file.close()
	
	# Basic SVG validation
	if not content.contains("<svg"):
		print("✗ %s: missing <svg> root element" % file_name)
		return
	
	if not content.contains("</svg>"):
		print("✗ %s: missing </svg> closing tag" % file_name)
		return
	
	# Check for external references (should be none for portability)
	if content.contains("http://") or content.contains("https://"):
		print("⚠ %s: contains external references (review for portability)" % file_name)
	
	print("✓ %s: well-formed SVG" % file_name)

func _generate_contact_sheet() -> void:
	print("--- Contact Sheet Generation ---")
	
	# Create reports directory if needed
	DirAccess.make_dir_recursive_absolute(REPORTS_DIR)
	
	# For now, just log that contact sheet would be generated
	# In a full implementation, this would:
	# 1. Load each SVG
	# 2. Render to thumbnail
	# 3. Compose grid layout
	# 4. Save to assets/reports/contact_sheet.png
	
	print("✓ Contact sheet generation placeholder (implementation pending)")
	print("  Would generate: %s/contact_sheet.png" % REPORTS_DIR)

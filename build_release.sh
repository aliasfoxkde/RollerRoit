#!/bin/bash
# Roller Riot release build script.
# Builds Windows, Linux and Web/WASM release exports from the pinned Godot
# version. Fails hard on any export error: a release build never substitutes
# placeholders. Outputs land in build/ with sha256 checksums.

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$PROJECT_DIR/game"
BUILD_DIR="$PROJECT_DIR/build"
GODOT_BIN="${GODOT_BIN:-$HOME/bin/godot}"

if ! command -v "$GODOT_BIN" &>/dev/null; then
	echo "Error: Godot not found at $GODOT_BIN" >&2
	exit 1
fi

EXPECTED_VERSION="4.7.2"
ACTUAL_VERSION="$("$GODOT_BIN" --version | head -n1)"
case "$ACTUAL_VERSION" in
"$EXPECTED_VERSION"*) ;;
*)
	echo "Error: expected Godot $EXPECTED_VERSION.x, got: $ACTUAL_VERSION" >&2
	exit 1
	;;
esac
echo "Godot: $ACTUAL_VERSION"

mkdir -p "$BUILD_DIR/web"

echo ""
echo "=== Windows Desktop ==="
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Windows Desktop" "$BUILD_DIR/roller-riot-windows.exe"

echo ""
echo "=== Linux ==="
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Linux" "$BUILD_DIR/roller-riot-linux.x86_64"
chmod +x "$BUILD_DIR/roller-riot-linux.x86_64"

echo ""
echo "=== Web ==="
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Web" "$BUILD_DIR/web/index.html"

echo ""
echo "=== Verify outputs ==="
fail=0
for f in "$BUILD_DIR/roller-riot-windows.exe" "$BUILD_DIR/roller-riot-linux.x86_64" "$BUILD_DIR/web/index.html"; do
	if [[ -s "$f" ]]; then
		echo "OK  $(du -h "$f" | cut -f1)  $f"
	else
		echo "FAIL missing or empty: $f" >&2
		fail=1
	fi
done
[[ $fail -eq 0 ]] || exit 1

echo ""
echo "=== Checksums ==="
(
	cd "$BUILD_DIR"
	sha256sum roller-riot-windows.exe roller-riot-linux.x86_64 web/index.html
)

echo ""
echo "Build complete: $BUILD_DIR"
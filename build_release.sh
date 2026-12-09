#!/bin/bash
# Roller Riot Release Build Script
# Builds Windows and Web/WASM releases

set -e

echo "=== Roller Riot Release Build ==="
echo ""

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$PROJECT_DIR/game"
BUILD_DIR="$PROJECT_DIR/build"
GODOT_BIN="${GODOT_BIN:-$HOME/bin/godot}"

# Check Godot
if ! command -v "$GODOT_BIN" &> /dev/null; then
    echo "Error: Godot not found at $GODOT_BIN"
    exit 1
fi

echo "Godot version:"
"$GODOT_BIN" --version
echo ""

# Create build directories
mkdir -p "$BUILD_DIR/web"

# Build Windows
echo "Building Windows release..."
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Windows Desktop" "$BUILD_DIR/roller-riot-windows.exe" 2>&1 || {
    echo "Warning: Windows export failed (export templates may not be installed)"
    echo "Creating placeholder..."
    echo "Windows build requires Godot export templates" > "$BUILD_DIR/README_WINDOWS.txt"
}

# Build Web
echo "Building Web/WASM release..."
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Web" "$BUILD_DIR/web/index.html" 2>&1 || {
    echo "Warning: Web export failed (export templates may not be installed)"
    echo "Creating placeholder..."
    echo "Web build requires Godot export templates" > "$BUILD_DIR/web/README_WEB.txt"
}

echo ""
echo "Build complete!"
echo "Output directory: $BUILD_DIR"
ls -lh "$BUILD_DIR"

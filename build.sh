#!/bin/bash
# Roller Riot Build Script
# Builds the game for release

set -e

echo "=== Roller Riot Build Script ==="
echo ""

# Configuration
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR="$PROJECT_DIR/game"
BUILD_DIR="$PROJECT_DIR/build"
GODOT_BIN="${GODOT_BIN:-godot}"

# Check Godot
if ! command -v "$GODOT_BIN" &> /dev/null; then
    echo "Error: Godot not found. Set GODOT_BIN environment variable."
    exit 1
fi

echo "Godot version:"
"$GODOT_BIN" --version
echo ""

# Create build directory
mkdir -p "$BUILD_DIR"

# Export presets
echo "Building exports..."

# Linux
echo "  Building Linux..."
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Linux" "$BUILD_DIR/roller-riot-linux.x86_64"

# Windows
echo "  Building Windows..."
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Windows Desktop" "$BUILD_DIR/roller-riot-windows.exe"


# Web
echo "  Building Web..."
mkdir -p "$BUILD_DIR/web"
"$GODOT_BIN" --headless --path "$GAME_DIR" --export-release "Web" "$BUILD_DIR/web/index.html"

echo ""
echo "Build complete!"
echo "Output directory: $BUILD_DIR"
ls -lh "$BUILD_DIR"

#!/bin/bash
# Build spotDL.app for macOS
set -e

echo "=== Building spotDL.app ==="
echo ""

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# Activate venv
source .venv/bin/activate

# Install build dependencies
echo "[1/3] Installing build tools..."
pip install pyinstaller --quiet

# Build
echo "[2/3] Building app (this takes a few minutes)..."
pyinstaller spotdl-app.spec --noconfirm --clean 2>&1 | tail -5

# Check output
if [ -d "dist/spotDL.app" ]; then
    echo "[3/3] Creating DMG..."
    # Create a simple DMG
    DMG_NAME="spotDL-mac.dmg"
    rm -f "dist/$DMG_NAME"
    hdiutil create -volname "spotDL" -srcfolder "dist/spotDL.app" -ov -format UDZO "dist/$DMG_NAME" 2>/dev/null && \
        echo "" && echo "=== Build complete ===" && \
        echo "  App:  dist/spotDL.app" && \
        echo "  DMG:  dist/$DMG_NAME" || \
        (echo "" && echo "=== Build complete ===" && echo "  App: dist/spotDL.app" && echo "  (DMG creation skipped)")

    echo ""
    echo "To test: open dist/spotDL.app"
    echo "To distribute: share dist/$DMG_NAME"
else
    echo ""
    echo "[!!] Build failed. Check output above for errors."
    exit 1
fi

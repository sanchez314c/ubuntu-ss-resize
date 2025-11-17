#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Ubuntu Screenshot Resize - Run from Source (Linux) ==="
echo ""

# Check dependencies
for cmd in inotifywait pngquant optipng jpegoptim getfattr setfattr debugfs numfmt; do
    if ! command -v "$cmd" &>/dev/null; then
        echo "ERROR: $cmd not found. Run ./install.sh first or:"
        echo "  sudo apt-get install inotify-tools pngquant optipng jpegoptim attr"
        exit 1
    fi
done
echo "All dependencies found."

# Run the main optimizer directly (foreground)
echo "Starting screenshot optimizer..."
echo "Watching: ${SCREENSHOT_WATCH_DIR:-$HOME/Pictures/Screenshots}"
echo "Press Ctrl+C to stop."
echo ""
bash scripts/screenshot-optimizer.sh

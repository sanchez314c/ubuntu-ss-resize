#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Ubuntu Screenshot Resize - Run from Source (macOS) ==="
echo ""
echo "NOTE: This tool is designed for Linux (ext4 + systemd)."
echo "Birth time preservation via debugfs is not available on macOS."
echo "The batch optimizer will run but timestamp restoration will be skipped."
echo ""

# Check dependencies (macOS uses different package managers)
for cmd in pngquant optipng jpegoptim; do
    if ! command -v "$cmd" &>/dev/null; then
        echo "ERROR: $cmd not found. Install via Homebrew:"
        echo "  brew install pngquant optipng jpegoptim"
        exit 1
    fi
done

echo "Running batch optimizer on existing screenshots..."
echo "(inotifywait-based monitoring is not available on macOS)"
echo ""
bash scripts/optimize-existing.sh "${1:-$HOME/Pictures/Screenshots}"

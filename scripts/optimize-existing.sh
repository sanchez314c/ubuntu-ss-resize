#!/bin/bash
#===============================================================================
# BATCH SCREENSHOT OPTIMIZER
# Optimizes all existing screenshots in the directory
# PRESERVES ALL TIMESTAMPS (birth time, modification time)
#
# Part of ubuntu-ss-resize
# https://github.com/sanchez314c/ubuntu-ss-resize
#===============================================================================

set -e
set -o pipefail

WATCH_DIR="${1:-$HOME/Pictures/Screenshots}"
QUALITY="${PNG_QUALITY:-65-80}"
DEVICE="${FS_DEVICE:-}"
# Auto-detect filesystem device if not specified
if [[ -z "$DEVICE" ]]; then
    DEVICE=$(df "$WATCH_DIR" 2>/dev/null | tail -1 | awk '{print $1}')
    if [[ -z "$DEVICE" ]]; then
        echo "WARNING: Could not detect filesystem device. Birth time preservation will be DISABLED."
        echo "         Set FS_DEVICE=/dev/sdXN to enable it."
    fi
fi

# Execute sudo command (requires sudoers NOPASSWD, see docs/CONFIGURATION.md)
run_sudo() {
    sudo "$@" 2>/dev/null
}

# Check if watch directory exists
if [[ ! -d "$WATCH_DIR" ]]; then
    echo "ERROR: Watch directory does not exist: $WATCH_DIR"
    echo "Create it first: mkdir -p $WATCH_DIR"
    exit 1
fi

echo "=========================================="
echo "BATCH SCREENSHOT OPTIMIZER"
echo "Directory: $WATCH_DIR"
echo "Quality: $QUALITY"
echo "Device: $DEVICE"
echo "=========================================="

total_original=0
total_new=0
count=0

cd "$WATCH_DIR" || exit 1

# Use nullglob so unmatched patterns expand to nothing instead of literals
shopt -s nullglob
for file in *.png *.PNG *.jpg *.jpeg *.JPG *.JPEG; do
    [[ -f "$file" ]] || continue

    # Skip already optimized
    if getfattr -n user.optimized "$file" &>/dev/null; then
        echo "SKIP (already optimized): $(basename "$file")"
        continue
    fi

    original_size=$(stat -c%s "$file" 2>/dev/null) || { echo "SKIP (disappeared): $(basename "$file")"; continue; }
    total_original=$((total_original + original_size))

    # Extract timestamp from filename
    if [[ "$file" =~ Screenshot\ from\ ([0-9]{4})-([0-9]{2})-([0-9]{2})\ ([0-9]{2})-([0-9]{2})-([0-9]{2})\. ]]; then
        timestamp="${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]} ${BASH_REMATCH[4]}:${BASH_REMATCH[5]}:${BASH_REMATCH[6]}"
        epoch=$(date -d "$timestamp" +%s)
    else
        timestamp=$(stat -c '%y' "$file" | cut -d'.' -f1)
        epoch=$(date -d "$timestamp" +%s)
    fi

    ext="${file##*.}"
    ext_lower=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

    echo -n "OPTIMIZING: $(basename "$file") ... "

    case "$ext_lower" in
        png)
            pngquant --quality="$QUALITY" --force --ext=.png --skip-if-larger "$file" 2>/dev/null || true
            optipng -o2 -quiet "$file" 2>/dev/null || true
            ;;
        jpg|jpeg)
            jpegoptim --strip-com --max=85 -q "$file" 2>/dev/null || true
            ;;
    esac

    # Restore birth time
    inode=$(stat -c %i "$file" 2>/dev/null) || { echo "SKIP (disappeared after optimize): $(basename "$file")"; continue; }
    run_sudo debugfs -w -R "set_inode_field <$inode> crtime @$epoch" "$DEVICE" || true

    # Restore modification time
    touch -d "$timestamp" "$file" 2>/dev/null || true

    # Mark as optimized
    setfattr -n user.optimized -v "true" "$file" 2>/dev/null || true

    new_size=$(stat -c%s "$file" 2>/dev/null) || new_size=0
    total_new=$((total_new + new_size))
    saved=$((original_size - new_size))

    echo "$(numfmt --to=iec "$original_size") -> $(numfmt --to=iec "$new_size") (saved $(numfmt --to=iec "$saved"))"
    count=$((count + 1))
done
shopt -u nullglob

# Drop caches once at the end
# Uses wrapper script if available, falls back to inline sh -c
if [[ -x /usr/local/bin/drop-caches.sh ]]; then
    run_sudo /usr/local/bin/drop-caches.sh || true
else
    run_sudo sh -c 'sync && echo 3 > /proc/sys/vm/drop_caches' || true
fi

echo "=========================================="
echo "BATCH OPTIMIZATION COMPLETE"
echo "Files processed: $count"
echo "Total original: $(numfmt --to=iec "$total_original")"
echo "Total optimized: $(numfmt --to=iec "$total_new")"
total_saved=$((total_original - total_new))
[[ $total_original -gt 0 ]] && percent=$((total_saved * 100 / total_original)) || percent=0
echo "Total saved: $(numfmt --to=iec "$total_saved") ($percent%)"
echo "=========================================="

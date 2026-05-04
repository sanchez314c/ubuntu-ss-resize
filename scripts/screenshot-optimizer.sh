#!/bin/bash
#===============================================================================
# SCREENSHOT OPTIMIZER SERVICE
# Monitors a directory for new screenshots and optimizes them automatically
# PRESERVES ALL TIMESTAMPS (birth time, modification time)
#
# Part of ubuntu-ss-resize
# https://github.com/sanchez314c/ubuntu-ss-resize
#===============================================================================

set -o pipefail

WATCH_DIR="${SCREENSHOT_WATCH_DIR:-$HOME/Pictures/Screenshots}"
LOG_FILE="${SCREENSHOT_LOG:-$HOME/.local/share/screenshot-optimizer.log}"
QUALITY="${PNG_QUALITY:-65-80}"  # pngquant quality range (lower = smaller)
DEVICE="${FS_DEVICE:-}"  # Filesystem device for debugfs (auto-detected if empty)
LOG_MAX_SIZE="${LOG_MAX_SIZE:-1048576}"  # 1MB default max log size

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Rotate log if it exceeds max size
rotate_log() {
    if [[ -f "$LOG_FILE" ]]; then
        local log_size
        log_size=$(stat -c%s "$LOG_FILE" 2>/dev/null || echo 0)
        if [[ "$log_size" -gt "$LOG_MAX_SIZE" ]]; then
            mv "$LOG_FILE" "${LOG_FILE}.1"
            log "Log rotated (previous log exceeded $(numfmt --to=iec "$LOG_MAX_SIZE"))"
        fi
    fi
}

# Auto-detect filesystem device if not specified
detect_device() {
    if [[ -z "$DEVICE" ]]; then
        DEVICE=$(df "$WATCH_DIR" 2>/dev/null | tail -1 | awk '{print $1}')
        if [[ -n "$DEVICE" ]]; then
            log "Auto-detected filesystem device: $DEVICE"
        else
            log "WARNING: Could not detect filesystem device. Birth time preservation will be DISABLED."
            log "         Set FS_DEVICE=/dev/sdXN in the service environment to enable it."
        fi
    fi
}

# Execute sudo command (requires sudoers NOPASSWD, see docs/CONFIGURATION.md)
run_sudo() {
    sudo "$@" 2>/dev/null
}

# Extract timestamp from filename: "Screenshot from 2026-01-09 18-07-30.png"
get_timestamp_from_filename() {
    local filename="$1"
    local base
    base=$(basename "$filename")

    if [[ "$base" =~ Screenshot\ from\ ([0-9]{4})-([0-9]{2})-([0-9]{2})\ ([0-9]{2})-([0-9]{2})-([0-9]{2})\. ]]; then
        echo "${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]} ${BASH_REMATCH[4]}:${BASH_REMATCH[5]}:${BASH_REMATCH[6]}"
    else
        # Fallback: use current file modification time
        stat -c '%y' "$filename" 2>/dev/null | cut -d'.' -f1
    fi
}

# Restore timestamps after optimization
restore_timestamps() {
    local file="$1"
    local timestamp="$2"

    if [[ -z "$timestamp" ]]; then
        log "WARNING: No timestamp to restore for $file"
        return 1
    fi

    # Convert to epoch for debugfs
    local epoch
    epoch=$(date -d "$timestamp" +%s 2>/dev/null)
    if [[ -z "$epoch" ]]; then
        log "WARNING: Could not parse timestamp: $timestamp"
        return 1
    fi

    # Get inode number
    local inode
    inode=$(stat -c %i "$file" 2>/dev/null)
    if [[ -z "$inode" ]]; then
        log "WARNING: Could not get inode for $file"
        return 1
    fi

    # Restore birth time using debugfs (requires sudo)
    run_sudo debugfs -w -R "set_inode_field <$inode> crtime @$epoch" "$DEVICE" || true

    # Restore modification and access time using touch
    touch -d "$timestamp" "$file" 2>/dev/null

    # Drop caches to ensure birth time change is visible
    # Uses wrapper script if available, falls back to inline sh -c
    if [[ -x /usr/local/bin/drop-caches.sh ]]; then
        run_sudo /usr/local/bin/drop-caches.sh || true
    else
        run_sudo sh -c 'sync && echo 3 > /proc/sys/vm/drop_caches' || true
    fi

    log "TIMESTAMPS RESTORED: $file -> $timestamp"
}

optimize_image() {
    local file="$1"
    local ext="${file##*.}"
    local ext_lower
    ext_lower=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    local original_size
    original_size=$(stat -c%s "$file" 2>/dev/null)

    # Skip if already optimized (check for marker in extended attributes)
    if getfattr -n user.optimized "$file" &>/dev/null; then
        log "SKIPPED (already optimized): $file"
        return 0
    fi

    # Skip temporary/partial files
    [[ "$file" == *.tmp ]] && return 0
    [[ "$file" == *.part ]] && return 0
    [[ "$file" == *~ ]] && return 0

    # CAPTURE ORIGINAL TIMESTAMP BEFORE OPTIMIZATION
    local original_timestamp
    original_timestamp=$(get_timestamp_from_filename "$file")

    log "OPTIMIZING: $file (original: $(numfmt --to=iec "$original_size"), timestamp: $original_timestamp)"

    case "$ext_lower" in
        png)
            # pngquant for lossy compression (significant size reduction)
            if pngquant --quality="$QUALITY" --force --ext=.png --skip-if-larger "$file" 2>/dev/null; then
                optipng -o2 -quiet "$file" 2>/dev/null || true
            else
                # If pngquant fails (already optimized), just run optipng
                optipng -o2 -quiet "$file" 2>/dev/null || true
            fi
            ;;
        jpg|jpeg)
            # jpegoptim for JPEG optimization (preserves EXIF by default, strip only comments)
            jpegoptim --strip-com --max=85 -q "$file" 2>/dev/null || true
            ;;
        webp)
            log "SKIPPED (WebP already efficient): $file"
            return 0
            ;;
        *)
            log "SKIPPED (unsupported format): $file"
            return 0
            ;;
    esac

    # RESTORE TIMESTAMPS AFTER OPTIMIZATION
    restore_timestamps "$file" "$original_timestamp"

    # Mark as optimized using extended attributes
    setfattr -n user.optimized -v "true" "$file" 2>/dev/null || true

    local new_size
    new_size=$(stat -c%s "$file" 2>/dev/null)
    local saved=$((original_size - new_size))
    local percent=0
    [[ $original_size -gt 0 ]] && percent=$((saved * 100 / original_size))

    log "COMPLETE: $file | $(numfmt --to=iec "$original_size") -> $(numfmt --to=iec "$new_size") | Saved: $(numfmt --to=iec "$saved") ($percent%)"
}

# Handle graceful shutdown
cleanup() {
    log "SERVICE STOPPING - Screenshot optimizer terminated"
    exit 0
}
trap cleanup SIGTERM SIGINT

# Rotate log if needed at startup
rotate_log

# Auto-detect device
detect_device

log "=========================================="
log "SCREENSHOT OPTIMIZER ACTIVATED"
log "Watching: $WATCH_DIR"
log "Quality setting: $QUALITY"
log "Filesystem device: $DEVICE"
log "Timestamp preservation: ENABLED"
log "=========================================="

# Ensure watch directory exists
if [[ ! -d "$WATCH_DIR" ]]; then
    log "ERROR: Watch directory does not exist: $WATCH_DIR"
    exit 1
fi

# Monitor for new files using inotifywait
# CLOSE_WRITE ensures file is fully written before processing
# MOVED_TO handles files moved into the directory
inotifywait -m -e close_write -e moved_to --format '%w%f' "$WATCH_DIR" 2>/dev/null | while read -r file; do
    # Small delay to ensure file is fully written
    sleep 0.5

    # Check if file still exists (might have been temp file)
    [[ -f "$file" ]] || continue

    # Process the file
    optimize_image "$file"
done

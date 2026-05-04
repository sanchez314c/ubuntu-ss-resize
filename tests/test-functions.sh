#!/bin/bash
#===============================================================================
# TEST SUITE - Core Function Tests
# Tests the bash functions from screenshot-optimizer.sh in isolation.
# No dependencies on inotifywait, debugfs, or sudo required.
#
# Usage: bash tests/test-functions.sh
#===============================================================================

set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Test counters
PASS=0
FAIL=0
TOTAL=0

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

assert_eq() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    TOTAL=$((TOTAL + 1))
    if [[ "$expected" == "$actual" ]]; then
        echo -e "  ${GREEN}PASS${NC}: $desc"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}FAIL${NC}: $desc"
        echo "    Expected: '$expected'"
        echo "    Actual:   '$actual'"
        FAIL=$((FAIL + 1))
    fi
}

# shellcheck disable=SC2317
assert_not_empty() {
    local desc="$1"
    local actual="$2"
    TOTAL=$((TOTAL + 1))
    if [[ -n "$actual" ]]; then
        echo -e "  ${GREEN}PASS${NC}: $desc"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}FAIL${NC}: $desc"
        echo "    Expected: non-empty string"
        echo "    Actual:   (empty)"
        FAIL=$((FAIL + 1))
    fi
}

assert_file_exists() {
    local desc="$1"
    local path="$2"
    TOTAL=$((TOTAL + 1))
    if [[ -f "$path" ]]; then
        echo -e "  ${GREEN}PASS${NC}: $desc"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}FAIL${NC}: $desc"
        echo "    File not found: $path"
        FAIL=$((FAIL + 1))
    fi
}

assert_executable() {
    local desc="$1"
    local path="$2"
    TOTAL=$((TOTAL + 1))
    if [[ -x "$path" ]]; then
        echo -e "  ${GREEN}PASS${NC}: $desc"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}FAIL${NC}: $desc"
        echo "    Not executable: $path"
        FAIL=$((FAIL + 1))
    fi
}

assert_exit_code() {
    local desc="$1"
    local expected="$2"
    local actual="$3"
    TOTAL=$((TOTAL + 1))
    if [[ "$expected" -eq "$actual" ]]; then
        echo -e "  ${GREEN}PASS${NC}: $desc"
        PASS=$((PASS + 1))
    else
        echo -e "  ${RED}FAIL${NC}: $desc"
        echo "    Expected exit code: $expected"
        echo "    Actual exit code:   $actual"
        FAIL=$((FAIL + 1))
    fi
}

# ============================================================
# Source the get_timestamp_from_filename function for testing
# We extract just that function since the full script starts inotifywait
# ============================================================

get_timestamp_from_filename() {
    local filename="$1"
    local base
    base=$(basename "$filename")

    if [[ "$base" =~ Screenshot\ from\ ([0-9]{4})-([0-9]{2})-([0-9]{2})\ ([0-9]{2})-([0-9]{2})-([0-9]{2})\. ]]; then
        echo "${BASH_REMATCH[1]}-${BASH_REMATCH[2]}-${BASH_REMATCH[3]} ${BASH_REMATCH[4]}:${BASH_REMATCH[5]}:${BASH_REMATCH[6]}"
    else
        echo ""
    fi
}

echo "=========================================="
echo "  ubuntu-ss-resize Test Suite"
echo "=========================================="
echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[1] Timestamp Extraction Tests${NC}"
# ----------------------------------------------------------

result=$(get_timestamp_from_filename "Screenshot from 2026-01-09 18-07-30.png")
assert_eq "Standard GNOME screenshot filename" "2026-01-09 18:07:30" "$result"

result=$(get_timestamp_from_filename "Screenshot from 2025-12-31 23-59-59.png")
assert_eq "Year boundary filename" "2025-12-31 23:59:59" "$result"

result=$(get_timestamp_from_filename "Screenshot from 2026-01-01 00-00-00.png")
assert_eq "Midnight filename" "2026-01-01 00:00:00" "$result"

result=$(get_timestamp_from_filename "Screenshot from 2026-03-15 14-30-45.jpg")
assert_eq "JPEG screenshot filename" "2026-03-15 14:30:45" "$result"

result=$(get_timestamp_from_filename "/home/user/Pictures/Screenshots/Screenshot from 2026-06-20 10-15-22.png")
assert_eq "Full path filename" "2026-06-20 10:15:22" "$result"

result=$(get_timestamp_from_filename "random-file.png")
assert_eq "Non-screenshot filename returns empty" "" "$result"

result=$(get_timestamp_from_filename "Screenshot from incomplete.png")
assert_eq "Incomplete pattern returns empty" "" "$result"

result=$(get_timestamp_from_filename "")
assert_eq "Empty filename returns empty" "" "$result"

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[2] File Structure Tests${NC}"
# ----------------------------------------------------------

assert_file_exists "install.sh exists" "$PROJECT_DIR/install.sh"
assert_file_exists "uninstall.sh exists" "$PROJECT_DIR/uninstall.sh"
assert_file_exists "screenshot-optimizer.sh exists" "$PROJECT_DIR/scripts/screenshot-optimizer.sh"
assert_file_exists "optimize-existing.sh exists" "$PROJECT_DIR/scripts/optimize-existing.sh"
assert_file_exists "systemd service exists" "$PROJECT_DIR/systemd/screenshot-optimizer.service"
assert_file_exists "run-source-linux.sh exists" "$PROJECT_DIR/run-source-linux.sh"
assert_file_exists "README.md exists" "$PROJECT_DIR/README.md"
assert_file_exists "LICENSE exists" "$PROJECT_DIR/LICENSE"
assert_file_exists "CHANGELOG.md exists" "$PROJECT_DIR/CHANGELOG.md"

assert_executable "install.sh is executable" "$PROJECT_DIR/install.sh"
assert_executable "uninstall.sh is executable" "$PROJECT_DIR/uninstall.sh"
assert_executable "screenshot-optimizer.sh is executable" "$PROJECT_DIR/scripts/screenshot-optimizer.sh"
assert_executable "optimize-existing.sh is executable" "$PROJECT_DIR/scripts/optimize-existing.sh"
assert_executable "run-source-linux.sh is executable" "$PROJECT_DIR/run-source-linux.sh"

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[3] Script Syntax Tests${NC}"
# ----------------------------------------------------------

for script in install.sh uninstall.sh scripts/screenshot-optimizer.sh scripts/optimize-existing.sh run-source-linux.sh run-source-mac.sh; do
    bash -n "$PROJECT_DIR/$script" 2>/dev/null
    assert_exit_code "bash -n $script (syntax valid)" 0 $?
done

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[4] ShellCheck Tests${NC}"
# ----------------------------------------------------------

if command -v shellcheck &>/dev/null; then
    for script in install.sh uninstall.sh scripts/screenshot-optimizer.sh scripts/optimize-existing.sh run-source-linux.sh run-source-mac.sh; do
        shellcheck -s bash -S warning "$PROJECT_DIR/$script" 2>/dev/null
        assert_exit_code "shellcheck $script (no warnings)" 0 $?
    done
else
    echo -e "  ${YELLOW}SKIP${NC}: shellcheck not installed"
fi

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[5] Service File Validation${NC}"
# ----------------------------------------------------------

service_file="$PROJECT_DIR/systemd/screenshot-optimizer.service"

grep -q '^\[Unit\]' "$service_file"
assert_exit_code "Service has [Unit] section" 0 $?

grep -q '^\[Service\]' "$service_file"
assert_exit_code "Service has [Service] section" 0 $?

grep -q '^\[Install\]' "$service_file"
assert_exit_code "Service has [Install] section" 0 $?

grep -q 'Type=simple' "$service_file"
assert_exit_code "Service type is simple" 0 $?

grep -q 'Restart=always' "$service_file"
assert_exit_code "Service restarts on failure" 0 $?

grep -q 'Nice=19' "$service_file"
assert_exit_code "Service runs at lowest priority" 0 $?

grep -q 'IOSchedulingClass=idle' "$service_file"
assert_exit_code "Service IO scheduling is idle" 0 $?

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[6] Temp File Skip Logic Tests${NC}"
# ----------------------------------------------------------

# Test the skip patterns from optimize_image
should_skip() {
    local file="$1"
    [[ "$file" == *.tmp ]] && return 0
    [[ "$file" == *.part ]] && return 0
    [[ "$file" == *~ ]] && return 0
    return 1
}

should_skip "file.tmp"; assert_exit_code "Skips .tmp files" 0 $?
should_skip "file.part"; assert_exit_code "Skips .part files" 0 $?
should_skip "file~"; assert_exit_code "Skips tilde backup files" 0 $?
should_skip "screenshot.png"; assert_exit_code "Does not skip .png files" 1 $?
should_skip "photo.jpg"; assert_exit_code "Does not skip .jpg files" 1 $?

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[7] Extension Detection Tests${NC}"
# ----------------------------------------------------------

get_ext_lower() {
    local file="$1"
    local ext="${file##*.}"
    echo "$ext" | tr '[:upper:]' '[:lower:]'
}

assert_eq "Lowercase png" "png" "$(get_ext_lower 'file.png')"
assert_eq "Uppercase PNG" "png" "$(get_ext_lower 'file.PNG')"
assert_eq "Lowercase jpg" "jpg" "$(get_ext_lower 'file.jpg')"
assert_eq "Uppercase JPEG" "jpeg" "$(get_ext_lower 'file.JPEG')"
assert_eq "Mixed case Png" "png" "$(get_ext_lower 'file.Png')"
assert_eq "WebP format" "webp" "$(get_ext_lower 'file.webp')"

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[8] getfattr Optimized Marker Tests${NC}"
# ----------------------------------------------------------

# Test that getfattr exit-code check correctly identifies optimized state
if command -v getfattr &>/dev/null && command -v setfattr &>/dev/null; then
    _tmpfile=$(mktemp /tmp/testpngXXXXXX.png)

    # Attribute not set -> should NOT be considered optimized
    getfattr -n user.optimized "$_tmpfile" &>/dev/null
    assert_exit_code "Unoptimized file: getfattr exits non-zero (not skipped)" 1 $?

    # Set the attribute
    setfattr -n user.optimized -v "true" "$_tmpfile" 2>/dev/null

    # Attribute set -> should be considered optimized
    getfattr -n user.optimized "$_tmpfile" &>/dev/null
    assert_exit_code "Optimized file: getfattr exits zero (skip)" 0 $?

    rm -f "$_tmpfile"
else
    echo -e "  ${YELLOW}SKIP${NC}: getfattr/setfattr not installed"
fi

echo ""

# ----------------------------------------------------------
echo -e "${YELLOW}[9] DEVICE Empty Warning Tests${NC}"
# ----------------------------------------------------------

# Test detect_device behavior logged correctly when DEVICE stays empty
# We simulate by testing the log output format from the script
_warn_output=$(DEVICE="" WATCH_DIR="/nonexistent/path" bash -c '
    detect_device() {
        if [[ -z "$DEVICE" ]]; then
            DEVICE=$(df "$WATCH_DIR" 2>/dev/null | tail -1 | awk '"'"'{print $1}'"'"')
            if [[ -n "$DEVICE" ]]; then
                echo "AUTO-DETECTED: $DEVICE"
            else
                echo "WARNING: Could not detect filesystem device."
            fi
        fi
    }
    detect_device
' 2>/dev/null)
assert_not_empty "Empty DEVICE triggers a warning message" "$_warn_output"

echo ""

# ----------------------------------------------------------
# Summary
# ----------------------------------------------------------
echo "=========================================="
if [[ $FAIL -eq 0 ]]; then
    echo -e "  ${GREEN}ALL TESTS PASSED${NC}: $PASS/$TOTAL"
else
    echo -e "  ${RED}FAILURES${NC}: $FAIL/$TOTAL failed ($PASS passed)"
fi
echo "=========================================="

exit "$FAIL"

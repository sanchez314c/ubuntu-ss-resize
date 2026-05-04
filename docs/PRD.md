# Product Requirements Document

**Project:** Ubuntu Screenshot Resize
**Version:** 1.0.2
**Author:** [J. Michaels](https://github.com/sanchez314c)
**Last Updated:** 2026-05-03

## Problem Statement

Screenshots on Ubuntu accumulate quickly and consume significant disk space. GNOME's screenshot tool saves unoptimized PNGs that are typically 2-5x larger than necessary. Manual optimization with tools like pngquant or optipng is tedious. Worse, these tools replace the original file, which resets the filesystem birth time (crtime) on ext4. This breaks chronological sorting in file managers, making it impossible to tell when a screenshot was actually taken.

There is no existing tool that solves all three problems at once: automatic compression, background operation, and full timestamp preservation including birth time.

## Solution

A systemd user service that monitors `~/Pictures/Screenshots` via inotifywait and automatically compresses new screenshots using pngquant + optipng (PNG) or jpegoptim (JPEG). After compression, it restores the original birth time via debugfs inode manipulation and the modification time via touch. Files are marked with extended attributes to prevent re-processing.

## Goals

1. Reduce screenshot file sizes by 40-70% with no visible quality loss
2. Preserve all timestamps (mtime AND birth time) so file sorting stays correct
3. Run silently in the background with zero user interaction after install
4. Start automatically on login via systemd user service
5. Never re-process already optimized files (xattr-based tracking)
6. One-command install, one-command uninstall

## Target Users

- Linux desktop users who take frequent screenshots (developers, writers, support staff)
- Users on smaller SSDs where disk space matters
- Anyone who wants fire-and-forget screenshot optimization
- Power users who care about accurate file metadata

## Scope

### In Scope
- Automatic monitoring and compression of PNG and JPEG screenshots
- Filesystem birth time preservation via debugfs on ext4
- Modification time preservation via touch
- Batch processing of existing screenshots
- systemd user service with auto-restart
- One-command install/uninstall scripts
- Configurable quality settings via environment variables
- Log rotation

### Out of Scope
- GUI or desktop notifications (CLI/service only)
- Non-ext4 birth time restoration (btrfs, xfs, zfs)
- Image format conversion (PNG to WebP, AVIF)
- Cloud sync or remote storage
- Windows or macOS native support

## Functional Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| FR-1 | Monitor a configurable directory for new PNG/JPEG files via inotifywait | Must |
| FR-2 | Compress PNG files using pngquant (lossy) then optipng (lossless) | Must |
| FR-3 | Compress JPEG files using jpegoptim | Must |
| FR-4 | Skip already-optimized files using extended attributes | Must |
| FR-5 | Skip temporary/partial files (.tmp, .part, ~) | Must |
| FR-6 | Restore birth time via debugfs after compression | Must |
| FR-7 | Restore modification time via touch after compression | Must |
| FR-8 | Extract original timestamp from GNOME filename pattern | Must |
| FR-9 | Fall back to stat mtime when filename pattern doesn't match | Must |
| FR-10 | Log all operations with original size, new size, and savings percentage | Must |
| FR-11 | Rotate log when it exceeds configurable max size | Should |
| FR-12 | Provide a batch optimizer for existing screenshots | Must |
| FR-13 | Provide install script that handles dependencies and service setup | Must |
| FR-14 | Provide uninstall script that cleanly removes all installed components | Must |
| FR-15 | Skip WebP files (already efficient) | Should |

## Non-Functional Requirements

| ID | Requirement | Target |
|----|-------------|--------|
| NFR-1 | CPU usage when idle | 0% (event-driven, not polling) |
| NFR-2 | Time from screenshot to optimization complete | < 3 seconds |
| NFR-3 | Visual quality loss at default settings | Imperceptible for UI screenshots |
| NFR-4 | Service recovery after crash | Automatic restart via systemd (5s delay) |
| NFR-5 | IO scheduling priority | Idle class (IOSchedulingClass=idle) |
| NFR-6 | CPU scheduling priority | Lowest (Nice=19) |
| NFR-7 | Disk overhead per tracked file | ~40 bytes (one extended attribute) |

## Technical Constraints

- Birth time restoration requires ext4 filesystem (debugfs is ext4-specific)
- debugfs requires sudo access (configurable via sudoers NOPASSWD)
- inotifywait requires inotify-tools package (Linux kernel feature)
- systemd required for service management (no init.d support)
- `echo 3 > /proc/sys/vm/drop_caches` requires sudo after debugfs inode modification

## Dependencies

| Package | Purpose | Required |
|---------|---------|----------|
| inotify-tools | Filesystem event monitoring | Yes |
| pngquant | Lossy PNG compression | Yes |
| optipng | Lossless PNG optimization | Yes |
| jpegoptim | JPEG optimization | Yes |
| attr | Extended attribute support (getfattr/setfattr) | Yes |
| e2fsprogs | debugfs for birth time restoration | Yes (pre-installed on Ubuntu) |
| coreutils | touch, stat, numfmt | Yes (pre-installed) |

## Success Metrics

| Metric | Target |
|--------|--------|
| Average PNG size reduction | 40-70% |
| Average JPEG size reduction | 15-30% |
| Timestamp accuracy after optimization | Exact match to original |
| Service uptime | 99.9% (auto-restart on failure) |
| False re-processing rate | 0% (xattr prevents it) |

## Risk Assessment

| Risk | Impact | Mitigation |
|------|--------|------------|
| debugfs corrupts inode | Data loss | debugfs only modifies crtime field; tested on ext4 only |
| pngquant increases file size | Wasted CPU | `--skip-if-larger` flag prevents this |
| inotifywait misses events | Unoptimized files | CLOSE_WRITE + MOVED_TO covers all creation patterns |
| sudo prompt blocks service | Service hangs | Documented sudoers NOPASSWD configuration |
| Log file grows unbounded | Disk usage | Log rotation at 1MB (configurable) |

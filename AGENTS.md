# AGENTS.md

## Project Overview

**Ubuntu Screenshot Resize** is a systemd user service that monitors `~/Pictures/Screenshots` via inotifywait and automatically compresses new screenshots using pngquant + optipng (PNG) or jpegoptim (JPEG), while preserving all timestamps including filesystem birth time via debugfs.

**Stack**: Bash, systemd, inotify-tools, pngquant, optipng, jpegoptim, debugfs

## Key Files

| File | Purpose |
|------|---------|
| `scripts/screenshot-optimizer.sh` | Main monitoring loop (inotifywait + optimize + timestamp restore) |
| `scripts/optimize-existing.sh` | One-shot batch optimizer for existing screenshots |
| `systemd/screenshot-optimizer.service` | Systemd user service definition |
| `install.sh` | Installs deps, copies scripts, enables service |
| `uninstall.sh` | Stops service, removes installed files |

## Architecture

1. inotifywait monitors CLOSE_WRITE and MOVED_TO events on the watch directory
2. On new file: capture original timestamp from filename pattern (`Screenshot from YYYY-MM-DD HH-MM-SS`)
3. Compress with pngquant (lossy) then optipng (lossless) for PNG, jpegoptim for JPEG
4. Restore birth time via `debugfs -w -R "set_inode_field"` (requires sudo)
5. Restore mtime via `touch -d`
6. Mark file with extended attribute `user.optimized` to prevent re-processing

## Commands

```bash
# Install
./install.sh

# Uninstall
./uninstall.sh

# Check status
systemctl --user status screenshot-optimizer

# View log
tail -f ~/.local/share/screenshot-optimizer.log

# Batch optimize existing
~/.local/bin/optimize-existing-screenshots.sh
```

## Gotchas

- debugfs requires sudo; configure sudoers NOPASSWD per docs/CONFIGURATION.md
- Only works on ext4 filesystems (debugfs is ext4-specific)
- The process drops kernel caches after birth time modification (uses wrapper script or inline sh -c)
- Files with `.tmp`, `.part`, or `~` suffix are skipped as partial writes
- Log rotation triggers at startup when log exceeds LOG_MAX_SIZE (default 1MB)

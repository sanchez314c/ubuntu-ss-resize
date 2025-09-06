# API Reference

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SCREENSHOT_WATCH_DIR` | `~/Pictures/Screenshots` | Directory to monitor for new files |
| `SCREENSHOT_LOG` | `~/.local/share/screenshot-optimizer.log` | Log file path |
| `PNG_QUALITY` | `65-80` | pngquant quality range (lower = smaller, more lossy) |
| `FS_DEVICE` | Auto-detected | Filesystem device for debugfs (e.g., `/dev/nvme0n1p1`) |
| `LOG_MAX_SIZE` | `1048576` | Max log file size in bytes before rotation (default 1MB) |

## Scripts

### screenshot-optimizer.sh

Main monitoring daemon. Runs continuously via inotifywait.

**Usage**: `bash scripts/screenshot-optimizer.sh`

**Functions**:

| Function | Purpose |
|----------|---------|
| `log(msg)` | Timestamped log output to file and stdout |
| `detect_device()` | Auto-detect ext4 device from watch directory |
| `run_sudo(cmd...)` | Execute command with sudo (requires sudoers NOPASSWD) |
| `get_timestamp_from_filename(file)` | Extract datetime from "Screenshot from YYYY-MM-DD HH-MM-SS" pattern |
| `restore_timestamps(file, timestamp)` | Restore birth time (debugfs) and mtime (touch) |
| `optimize_image(file)` | Full optimization pipeline: compress, restore timestamps, mark as done |
| `cleanup()` | SIGTERM/SIGINT handler for graceful shutdown |

### optimize-existing.sh

One-shot batch processor for existing screenshots.

**Usage**: `~/.local/bin/optimize-existing-screenshots.sh`

### install.sh

**Usage**: `./install.sh`
**Requires**: Non-root user, sudo access for apt
**Installs**: inotify-tools, pngquant, optipng, jpegoptim, attr

### uninstall.sh

**Usage**: `./uninstall.sh`
**Removes**: Installed scripts, systemd service, disables service

## Systemd Service

### Commands

```bash
systemctl --user status screenshot-optimizer   # Check status
systemctl --user start screenshot-optimizer    # Start
systemctl --user stop screenshot-optimizer     # Stop
systemctl --user restart screenshot-optimizer  # Restart
systemctl --user enable screenshot-optimizer   # Enable on login
systemctl --user disable screenshot-optimizer  # Disable on login
```

## Extended Attributes

| Attribute | Value | Purpose |
|-----------|-------|---------|
| `user.optimized` | `"true"` | Marks file as already processed (prevents re-optimization) |

Check: `getfattr -n user.optimized <file>`
Set: `setfattr -n user.optimized -v "true" <file>`

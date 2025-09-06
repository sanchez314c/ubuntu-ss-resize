# Architecture

## System Overview

```
systemd user service
        |
        v
screenshot-optimizer.sh (main loop)
        |
        v
inotifywait (monitors ~/Pictures/Screenshots)
        |
        v  CLOSE_WRITE or MOVED_TO event
        |
  ┌─────┴─────┐
  │ PNG file?  │──yes──> pngquant (lossy) -> optipng (lossless)
  │ JPEG file? │──yes──> jpegoptim
  │ Other?     │──────> skip
  └────────────┘
        |
        v
  Restore timestamps:
  1. Extract timestamp from filename regex
  2. debugfs set_inode_field crtime (birth time, requires sudo)
  3. touch -d (modification time)
  4. sync + drop caches
        |
        v
  Mark with xattr user.optimized=true
        |
        v
  Log results (original size -> new size, savings %)
```

## Components

### screenshot-optimizer.sh
Main monitoring daemon. Runs an infinite loop via `inotifywait -m` piped to a while-read loop. Each detected file goes through `optimize_image()` which:
1. Checks extended attributes to skip already-optimized files
2. Skips temp files (`.tmp`, `.part`, `~`)
3. Captures original timestamp from filename pattern
4. Runs format-specific compression
5. Restores timestamps via `restore_timestamps()`
6. Marks file as optimized via setfattr

### optimize-existing.sh
One-shot script that finds all PNG/JPEG files in the watch directory and runs them through the same optimization pipeline. Used for initial setup when screenshots already exist.

### install.sh
Installer that:
1. Installs apt dependencies (inotify-tools, pngquant, optipng, jpegoptim, attr)
2. Copies scripts to `~/.local/bin/`
3. Copies systemd service to `~/.config/systemd/user/`
4. Detects filesystem device and updates service config
5. Enables and starts the service

### uninstall.sh
Stops service, disables it, removes installed scripts and service file.

### systemd/screenshot-optimizer.service
User-level systemd service definition. Configured to restart on failure.

## Data Flow

```
New screenshot file
  -> inotifywait event
  -> optimize_image()
  -> pngquant/optipng or jpegoptim (modifies file in place)
  -> restore_timestamps() (debugfs + touch)
  -> setfattr user.optimized=true
  -> log entry with size savings
```

## File Locations (Post-Install)

| File | Location |
|------|----------|
| Main script | `~/.local/bin/screenshot-optimizer.sh` |
| Batch script | `~/.local/bin/optimize-existing-screenshots.sh` |
| Service file | `~/.config/systemd/user/screenshot-optimizer.service` |
| Log file | `~/.local/share/screenshot-optimizer.log` |
| Watch dir | `~/Pictures/Screenshots` |

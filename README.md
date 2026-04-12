# Ubuntu Screenshot Resize

Automatic screenshot optimization service for Ubuntu/Linux that monitors your Screenshots folder and compresses new images while **preserving all timestamps** (including filesystem birth time).

## Features

- **Automatic Optimization**: Monitors Screenshots folder and compresses new images instantly
- **Timestamp Preservation**: Preserves both modification time AND filesystem birth time (Created date)
- **Significant Size Reduction**: 40-70% smaller files with minimal visual difference
- **Systemd Integration**: Runs as a user service, starts automatically on login
- **Smart Skip**: Won't re-process already optimized images
- **Multiple Formats**: Supports PNG, JPEG, and skips already-efficient WebP

## Requirements

- Ubuntu 20.04+ or other systemd-based Linux distribution
- ext4 filesystem (for birth time preservation)
- sudo access (for debugfs birth time restoration)

## Quick Install

```bash
git clone https://github.com/sanchez314c/ubuntu-ss-resize.git
cd ubuntu-ss-resize
./install.sh
```

## Quick Uninstall

```bash
cd ubuntu-ss-resize
./uninstall.sh
```

## How It Works

1. **inotifywait** monitors `~/Pictures/Screenshots` for new files
2. When a screenshot is saved, waits for write completion
3. **pngquant** applies lossy compression (65-80% quality - visually near-identical)
4. **optipng** applies additional lossless optimization
5. **debugfs** restores the original birth time (Linux kernel limitation workaround)
6. **touch** restores the original modification time
7. Extended attributes mark files as processed to prevent re-optimization

## Configuration

Edit the systemd service file or set environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `SCREENSHOT_WATCH_DIR` | `~/Pictures/Screenshots` | Directory to monitor |
| `PNG_QUALITY` | `65-80` | pngquant quality range (lower = smaller) |
| `FS_DEVICE` | (auto-detected) | Filesystem device for debugfs |
| `SCREENSHOT_LOG` | `~/.local/share/screenshot-optimizer.log` | Log file location |

## Commands

```bash
# Check service status
systemctl --user status screenshot-optimizer

# View live log
tail -f ~/.local/share/screenshot-optimizer.log

# Restart service
systemctl --user restart screenshot-optimizer

# Stop service
systemctl --user stop screenshot-optimizer

# Optimize existing screenshots (one-time)
~/.local/bin/optimize-existing-screenshots.sh
```

## Typical Results

| File Type | Original | Optimized | Savings |
|-----------|----------|-----------|---------|
| PNG Screenshot (UI) | 2.5 MB | 800 KB | 68% |
| PNG Screenshot (Photo) | 5.0 MB | 2.1 MB | 58% |
| JPEG Screenshot | 1.2 MB | 900 KB | 25% |

## Technical Notes

### Why debugfs?

Linux does not provide a userspace API to modify filesystem birth time (crtime). When PNG optimizers "compress" a file, they actually delete the original and create a new file, which resets the birth time to "now".

The only way to restore birth time on a mounted ext4 filesystem is using `debugfs` to directly modify the inode, followed by dropping kernel caches.

### Dependencies

Installed automatically by `install.sh`:
- `inotify-tools` - filesystem monitoring
- `pngquant` - lossy PNG compression
- `optipng` - lossless PNG optimization
- `jpegoptim` - JPEG optimization
- `attr` - extended attributes support

## License

MIT License - See [LICENSE](LICENSE)

## Author

Created by [J. Michaels](https://github.com/sanchez314c)

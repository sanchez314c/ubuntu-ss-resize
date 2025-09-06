# Configuration Guide

## Environment Variables

The screenshot optimizer can be configured using environment variables, either in the systemd service file or exported in your shell.

### SCREENSHOT_WATCH_DIR

**Default:** `~/Pictures/Screenshots`

The directory to monitor for new screenshots.

```bash
Environment="SCREENSHOT_WATCH_DIR=/home/user/Screenshots"
```

### PNG_QUALITY

**Default:** `65-80`

Quality range for pngquant compression. Lower values = smaller files but more quality loss.

- `80-100` - High quality, minimal compression (~20-30% reduction)
- `65-80` - Balanced (default) (~40-60% reduction)
- `45-65` - Aggressive compression (~60-75% reduction)

```bash
Environment="PNG_QUALITY=45-65"
```

### FS_DEVICE

**Default:** Auto-detected from watch directory

The filesystem device for debugfs operations. Usually auto-detected correctly.

```bash
Environment="FS_DEVICE=/dev/sda1"
```

### SCREENSHOT_LOG

**Default:** `~/.local/share/screenshot-optimizer.log`

Location of the log file.

```bash
Environment="SCREENSHOT_LOG=/var/log/screenshot-optimizer.log"
```

## Passwordless Sudo (Required for Background Service)

For seamless operation without password prompts, configure sudoers:

```bash
sudo visudo -f /etc/sudoers.d/screenshot-optimizer
```

Add (replace `yourusername` with your actual username):
```
yourusername ALL=(ALL) NOPASSWD: /usr/sbin/debugfs
yourusername ALL=(ALL) NOPASSWD: /usr/local/bin/drop-caches.sh
```

Then create the wrapper script for cache dropping:
```bash
sudo tee /usr/local/bin/drop-caches.sh > /dev/null << 'SCRIPT'
#!/bin/bash
sync && echo 3 > /proc/sys/vm/drop_caches
SCRIPT
sudo chmod +x /usr/local/bin/drop-caches.sh
```

This is more secure than granting NOPASSWD to `/bin/sh`, which would allow unrestricted root shell access.

## Modifying the Service

Edit the service file:

```bash
systemctl --user edit screenshot-optimizer.service
```

Or edit directly:

```bash
nano ~/.config/systemd/user/screenshot-optimizer.service
```

After changes, reload and restart:

```bash
systemctl --user daemon-reload
systemctl --user restart screenshot-optimizer.service
```

## Multiple Watch Directories

To monitor multiple directories, create additional service instances:

1. Copy the service file:
   ```bash
   cp ~/.config/systemd/user/screenshot-optimizer.service \
      ~/.config/systemd/user/screenshot-optimizer-downloads.service
   ```

2. Edit the new service to change `SCREENSHOT_WATCH_DIR`

3. Enable and start the new service:
   ```bash
   systemctl --user enable screenshot-optimizer-downloads.service
   systemctl --user start screenshot-optimizer-downloads.service
   ```

## Disabling Timestamp Preservation

If you don't need birth time preservation and want simpler operation:

1. Edit `~/.local/bin/screenshot-optimizer.sh`
2. Comment out the `restore_timestamps` function call
3. Remove the debugfs and cache-dropping commands

This eliminates the need for sudo but loses the "Created" date accuracy.

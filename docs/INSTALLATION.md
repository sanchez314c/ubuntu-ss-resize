# Installation

## Prerequisites

- Ubuntu 20.04+ or systemd-based Linux distribution
- ext4 filesystem (for birth time preservation)
- sudo access (for debugfs)

## Automated Install

```bash
git clone https://github.com/sanchez314c/ubuntu-ss-resize.git
cd ubuntu-ss-resize
./install.sh
```

The installer:
1. Installs dependencies via apt: `inotify-tools`, `pngquant`, `optipng`, `jpegoptim`, `attr`
2. Copies scripts to `~/.local/bin/`
3. Installs systemd user service
4. Auto-detects filesystem device for debugfs
5. Enables and starts the service

## Post-Install Configuration

### Passwordless sudo (recommended)

To avoid password prompts when the service restores timestamps:

```bash
sudo visudo
```

Add this line (replace `username` with your actual username):

```
username ALL=(ALL) NOPASSWD: /usr/sbin/debugfs, /bin/sh -c sync*
```

### Custom Watch Directory

Edit `~/.config/systemd/user/screenshot-optimizer.service`:

```ini
Environment="SCREENSHOT_WATCH_DIR=/path/to/your/screenshots"
```

Then reload:

```bash
systemctl --user daemon-reload
systemctl --user restart screenshot-optimizer
```

### Adjust Quality

Set `PNG_QUALITY` in the service environment. Lower values = smaller files:

```ini
Environment="PNG_QUALITY=50-70"
```

## Verification

```bash
# Check service is running
systemctl --user status screenshot-optimizer

# Take a screenshot and check the log
tail -f ~/.local/share/screenshot-optimizer.log
```

## Uninstall

```bash
cd ubuntu-ss-resize
./uninstall.sh
```

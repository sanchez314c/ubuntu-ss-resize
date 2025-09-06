# Deployment

## Installation Methods

### Git Clone (Primary)

```bash
git clone https://github.com/sanchez314c/ubuntu-ss-resize.git
cd ubuntu-ss-resize
./install.sh
```

### Manual Copy

Copy scripts directly:

```bash
cp scripts/screenshot-optimizer.sh ~/.local/bin/
cp scripts/optimize-existing.sh ~/.local/bin/optimize-existing-screenshots.sh
cp systemd/screenshot-optimizer.service ~/.config/systemd/user/
chmod +x ~/.local/bin/screenshot-optimizer.sh
chmod +x ~/.local/bin/optimize-existing-screenshots.sh
systemctl --user daemon-reload
systemctl --user enable --now screenshot-optimizer
```

## Platform Support

| Platform | Status | Notes |
|----------|--------|-------|
| Ubuntu 20.04+ | Supported | Primary target |
| Ubuntu 22.04+ | Supported | Tested |
| Debian 11+ | Should work | Uses same tools |
| Fedora | Partial | Need `dnf` instead of `apt` in installer |
| Arch | Partial | Need `pacman` instead of `apt` in installer |
| macOS | Not supported | No inotifywait, no debugfs, no ext4 |
| Windows | Not supported | No systemd, no ext4 |

## Post-Deployment Verification

```bash
# Service running?
systemctl --user status screenshot-optimizer

# Take a screenshot, then check:
tail -5 ~/.local/share/screenshot-optimizer.log

# Verify timestamp preservation
stat ~/Pictures/Screenshots/latest-screenshot.png
```

## Undeployment

```bash
./uninstall.sh
```

Or manually:

```bash
systemctl --user stop screenshot-optimizer
systemctl --user disable screenshot-optimizer
rm ~/.local/bin/screenshot-optimizer.sh
rm ~/.local/bin/optimize-existing-screenshots.sh
rm ~/.config/systemd/user/screenshot-optimizer.service
systemctl --user daemon-reload
```

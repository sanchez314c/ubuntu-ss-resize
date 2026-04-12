# Contributing to ubuntu-ss-resize

Thanks for your interest in contributing.

## Dev Setup

You need a systemd-based Linux distribution (Ubuntu 20.04+) with an ext4 filesystem.

Install dependencies:

```bash
sudo apt-get install inotify-tools pngquant optipng jpegoptim attr
```

No build step is required. The project is pure bash scripts.

## Project Structure

```
scripts/screenshot-optimizer.sh      # Main service daemon (inotify loop + optimization)
scripts/optimize-existing.sh         # Batch optimizer for pre-existing files
systemd/screenshot-optimizer.service # systemd user service unit
install.sh                           # Installer (copies scripts, enables service)
uninstall.sh                         # Uninstaller (removes service and scripts)
```

## Code Conventions

- Bash scripts use `set -e` in installers to fail fast
- All scripts include a header block with description and project URL
- Environment variables are defined at the top of each script with defaults
- Functions are named with underscores: `restore_timestamps`, `detect_device`
- Log lines use the format: `[YYYY-MM-DD HH:MM:SS] MESSAGE`
- Extended attributes use the `user.optimized` namespace

## Testing

There is no automated test suite. Manual validation steps:

1. Run `./install.sh` and verify the service starts:
   ```bash
   systemctl --user status screenshot-optimizer
   ```

2. Take a screenshot and check the log for optimization output:
   ```bash
   tail -f ~/.local/share/screenshot-optimizer.log
   ```

3. Verify timestamps are preserved:
   ```bash
   stat ~/Pictures/Screenshots/somefile.png
   ```

4. Run `./uninstall.sh` and verify clean removal.

## Pull Request Process

1. Fork the repo and create a feature branch
2. Make your changes with clear commit messages
3. Test manually on Ubuntu with an ext4 filesystem
4. Submit a PR using the template in `.github/PULL_REQUEST_TEMPLATE.md`
5. Reference any related issues

## Reporting Bugs

Use the GitHub issue tracker with the bug report template. Include your Ubuntu version, filesystem type (`df -T ~/Pictures/Screenshots`), and log output.

## Code of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

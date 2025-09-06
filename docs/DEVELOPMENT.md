# Development

## Environment Setup

Pure bash project. No build tools needed.

### Requirements
- Ubuntu/Linux with GNOME (for screenshot testing)
- ext4 filesystem
- bash 4+

### Getting Started

```bash
git clone https://github.com/sanchez314c/ubuntu-ss-resize.git
cd ubuntu-ss-resize
```

## Project Structure

```
ubuntu-ss-resize/
├── scripts/
│   ├── screenshot-optimizer.sh    # Main monitoring daemon
│   └── optimize-existing.sh       # Batch optimizer for existing files
├── systemd/
│   └── screenshot-optimizer.service  # Systemd user service definition
├── resources/
│   └── icons/                     # Application icons
├── tests/                         # Test directory
├── install.sh                     # Automated installer
├── uninstall.sh                   # Automated uninstaller
└── docs/                          # Documentation
```

## Making Changes

### Modifying the Optimizer

Edit `scripts/screenshot-optimizer.sh`. Key functions:

- `optimize_image()` - Main optimization logic per file
- `restore_timestamps()` - Birth time + mtime restoration
- `get_timestamp_from_filename()` - Regex extraction from screenshot names
- `detect_device()` - Auto-detect ext4 device for debugfs
- `run_sudo()` - Elevated privilege execution wrapper

### Testing Changes

```bash
# Run the script directly (not as service)
bash scripts/screenshot-optimizer.sh

# Copy a PNG into ~/Pictures/Screenshots and watch the output
cp /path/to/test.png ~/Pictures/Screenshots/

# Check the log
tail -f ~/.local/share/screenshot-optimizer.log
```

### Reinstalling After Changes

```bash
./install.sh  # Re-copies scripts and restarts service
```

## Code Conventions

- `log()` function for all output (timestamped)
- `set -e` in installer scripts
- Color codes for installer output (GREEN, YELLOW, RED)
- Extended attributes for state tracking
- Numbered steps in install/uninstall output

#!/bin/bash
#===============================================================================
# UBUNTU SCREENSHOT RESIZE - INSTALLER
# Installs the screenshot optimizer service and dependencies
#===============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "=========================================="
echo "  Ubuntu Screenshot Resize - Installer"
echo "=========================================="
echo

# Check if running as root (shouldn't be)
if [[ $EUID -eq 0 ]]; then
    echo -e "${RED}ERROR: Do not run this script as root.${NC}"
    echo "Run as your normal user. Sudo will be used when needed."
    exit 1
fi

# Check for systemd
if ! command -v systemctl &>/dev/null; then
    echo -e "${RED}ERROR: systemd not found. This script requires a systemd-based system.${NC}"
    exit 1
fi

echo -e "${YELLOW}[1/5]${NC} Installing dependencies..."
sudo apt-get update -qq
sudo apt-get install -y inotify-tools pngquant optipng jpegoptim attr

echo -e "${YELLOW}[2/5]${NC} Creating directories..."
mkdir -p ~/.local/bin
mkdir -p ~/.config/systemd/user
mkdir -p ~/.local/share

echo -e "${YELLOW}[3/5]${NC} Installing scripts..."
cp "$SCRIPT_DIR/scripts/screenshot-optimizer.sh" ~/.local/bin/
cp "$SCRIPT_DIR/scripts/optimize-existing.sh" ~/.local/bin/optimize-existing-screenshots.sh
chmod +x ~/.local/bin/screenshot-optimizer.sh
chmod +x ~/.local/bin/optimize-existing-screenshots.sh

echo -e "${YELLOW}[4/5]${NC} Installing systemd service..."
cp "$SCRIPT_DIR/systemd/screenshot-optimizer.service" ~/.config/systemd/user/

# Detect filesystem device and update service file
WATCH_DIR="$HOME/Pictures/Screenshots"
if [[ -d "$WATCH_DIR" ]]; then
    FS_DEVICE=$(df "$WATCH_DIR" 2>/dev/null | tail -1 | awk '{print $1}')
    if [[ -n "$FS_DEVICE" ]]; then
        sed -i "s|# Environment=\"FS_DEVICE=.*\"|Environment=\"FS_DEVICE=$FS_DEVICE\"|" ~/.config/systemd/user/screenshot-optimizer.service
        echo "  Detected filesystem device: $FS_DEVICE"
    fi
else
    echo -e "${YELLOW}  Note: ~/Pictures/Screenshots does not exist. Creating it...${NC}"
    mkdir -p "$WATCH_DIR"
fi

echo -e "${YELLOW}[5/5]${NC} Enabling and starting service..."
systemctl --user daemon-reload
systemctl --user enable screenshot-optimizer.service
systemctl --user start screenshot-optimizer.service

echo
echo -e "${GREEN}=========================================="
echo "  Installation Complete!"
echo "==========================================${NC}"
echo
echo "The screenshot optimizer service is now running."
echo
echo "Commands:"
echo "  systemctl --user status screenshot-optimizer  # Check status"
echo "  tail -f ~/.local/share/screenshot-optimizer.log  # View log"
echo "  ~/.local/bin/optimize-existing-screenshots.sh  # Optimize existing files"
echo
echo -e "${YELLOW}Note:${NC} The service requires sudo for timestamp preservation."
echo "Configure passwordless sudo for the service. See docs/CONFIGURATION.md or run:"
echo "  sudo visudo -f /etc/sudoers.d/screenshot-optimizer"
echo "Then add:"
echo "  $USER ALL=(ALL) NOPASSWD: /usr/sbin/debugfs"
echo "  $USER ALL=(ALL) NOPASSWD: /usr/local/bin/drop-caches.sh"
echo

#!/bin/bash
#===============================================================================
# UBUNTU SCREENSHOT RESIZE - UNINSTALLER
# Removes the screenshot optimizer service and optionally dependencies
#===============================================================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "=========================================="
echo "  Ubuntu Screenshot Resize - Uninstaller"
echo "=========================================="
echo

# Check if running as root (shouldn't be)
if [[ $EUID -eq 0 ]]; then
    echo -e "${RED}ERROR: Do not run this script as root.${NC}"
    echo "Run as your normal user."
    exit 1
fi

echo -e "${YELLOW}[1/4]${NC} Stopping service..."
systemctl --user stop screenshot-optimizer.service 2>/dev/null || true
systemctl --user disable screenshot-optimizer.service 2>/dev/null || true

echo -e "${YELLOW}[2/4]${NC} Removing systemd service..."
rm -f ~/.config/systemd/user/screenshot-optimizer.service
systemctl --user daemon-reload

echo -e "${YELLOW}[3/4]${NC} Removing scripts..."
rm -f ~/.local/bin/screenshot-optimizer.sh
rm -f ~/.local/bin/optimize-existing-screenshots.sh

echo -e "${YELLOW}[4/4]${NC} Cleaning up..."
# Keep the log file for reference, but inform user
if [[ -f ~/.local/share/screenshot-optimizer.log ]]; then
    echo "  Log file preserved at: ~/.local/share/screenshot-optimizer.log"
    echo "  Delete manually if not needed: rm ~/.local/share/screenshot-optimizer.log"
fi

echo
echo -e "${GREEN}=========================================="
echo "  Uninstallation Complete!"
echo "==========================================${NC}"
echo
echo "The screenshot optimizer service has been removed."
echo
echo -e "${YELLOW}Note:${NC} Dependencies (pngquant, optipng, etc.) were NOT removed."
echo "To remove them manually:"
echo "  sudo apt-get remove pngquant optipng jpegoptim inotify-tools"
echo
echo "Your screenshots were NOT modified. Any optimized images remain optimized."
echo "The 'user.optimized' extended attribute remains on processed files."
echo "To clear it from all files:"
echo "  cd ~/Pictures/Screenshots && for f in *.png; do setfattr -x user.optimized \"\$f\" 2>/dev/null; done"
echo

# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.2] - 2026-04-07

### Security
- Removed SUDO_PASS environment variable from all scripts (was piping cleartext passwords)
- Scripts now require sudoers NOPASSWD configuration only
- Added secure drop-caches wrapper script pattern (avoids granting NOPASSWD to /bin/sh)
- Updated sudoers examples across all documentation

### Added
- Test suite with 52 tests (tests/test-functions.sh)
- GitHub Actions CI workflow for shellcheck validation (.github/workflows/shellcheck.yml)
- Full PRD with requirements, constraints, risks, and metrics

### Changed
- Updated VERSION_MAP.md, SECURITY.md, API.md, DOCUMENTATION_INDEX.md for 1.0.2
- Updated TODO.md to reflect completed items
- Cleaned up old backup files from project root

### Removed
- SUDO_PASS support from screenshot-optimizer.sh, optimize-existing.sh, systemd service
- Stale .gitkeep from tests/ directory (now has content)

## [1.0.1] - 2026-03-14

### Fixed
- Fixed shellcheck parse error in optimize-existing.sh (invalid `2>/dev/null` on for-loop glob)
- Added `set -e` and `set -o pipefail` to both core scripts for proper error propagation
- Fixed all SC2155 warnings: separated `local` declarations from command assignments
- Quoted all variables in `numfmt` calls to prevent word splitting on empty values
- Added `shopt -s nullglob` in batch optimizer to handle empty glob patterns correctly
- Added explicit `|| true` guards on non-critical commands (compression, setfattr, debugfs)
- Added SUDO_PASS deprecation warning at runtime when the variable is set
- Fixed AGENTS.md header (was incorrectly showing `# CLAUDE.md`)
- Fixed run-source-mac.sh: removed broken fswatch conditional that called inotifywait-based script
- Fixed README.md: changed FS_DEVICE default from hardcoded `/dev/nvme0n1p1` to `(auto-detected)`
- Added missing dependency checks in run-source-linux.sh (getfattr, setfattr, debugfs, numfmt)
- Fixed incorrect sudoers example in docs/CONFIGURATION.md
- Added watch directory existence check with helpful error in optimize-existing.sh
- Added log rotation at startup (rotates when log exceeds 1MB)

## [1.0.0] - 2026-02-03

### Added
- Initial release
- Automatic screenshot optimization via systemd user service
- inotify-based file monitoring
- PNG optimization with pngquant + optipng
- JPEG optimization with jpegoptim
- Full timestamp preservation (birth time + modification time)
- debugfs-based birth time restoration for ext4 filesystems
- Extended attributes to track processed files
- Batch optimization script for existing screenshots
- Install and uninstall scripts
- Comprehensive documentation

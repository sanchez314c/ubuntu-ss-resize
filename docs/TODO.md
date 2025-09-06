# TODO

## Known Issues

- [ ] Birth time restoration only works on ext4 (no btrfs/xfs support)
- [x] ~~SUDO_PASS env var is a security concern~~ (removed in 1.0.2, sudoers NOPASSWD only)
- [x] ~~No automated tests~~ (test suite added in 1.0.2)
- [ ] macOS/Windows run scripts are placeholders (Linux-only tool)

## Planned Features

- [ ] Support for btrfs birth time restoration
- [ ] Configurable quality presets (low/medium/high)
- [ ] Desktop notification on optimization (optional)
- [ ] Statistics dashboard (total files processed, total space saved)
- [ ] AVIF/WebP conversion option for maximum compression
- [ ] Exclude patterns (skip certain filenames)

## Technical Debt

- [x] ~~Add shellcheck CI validation~~ (added in 1.0.2)
- [x] ~~Add bats tests for core functions~~ (bash test suite added in 1.0.2)
- [ ] Fedora/Arch installer support (dnf/pacman)
- [x] ~~Remove SUDO_PASS support, document sudoers-only approach~~ (done in 1.0.2)

# Development Workflow

## Branching

```
main ─── stable release
  └── feature/<name>
  └── fix/<name>
```

## Development Cycle

1. Branch from `main`
2. Edit scripts in `scripts/`
3. Test by running `./install.sh` then taking screenshots
4. Check `~/.local/share/screenshot-optimizer.log` for results
5. Verify timestamps with `stat` on optimized files
6. Commit with conventional format
7. Open PR

## Testing

No automated tests. Manual verification:

```bash
# Install
./install.sh

# Take a screenshot (GNOME: PrintScreen)
# Check log for optimization results
tail -f ~/.local/share/screenshot-optimizer.log

# Verify timestamps preserved
stat ~/Pictures/Screenshots/<latest-screenshot>.png

# Uninstall
./uninstall.sh
```

## Release

1. Update `CHANGELOG.md`
2. Update `VERSION_MAP.md`
3. Tag: `git tag v1.x.x`
4. Push: `git push origin main --tags`

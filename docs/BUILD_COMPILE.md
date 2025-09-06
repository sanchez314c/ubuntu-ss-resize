# Build & Compile

## No Build Required

Ubuntu Screenshot Resize is a pure bash project. No compilation or build step needed.

## Dependencies

Installed automatically by `install.sh`:

| Package | Purpose |
|---------|---------|
| `inotify-tools` | Filesystem event monitoring (`inotifywait`) |
| `pngquant` | Lossy PNG compression |
| `optipng` | Lossless PNG optimization |
| `jpegoptim` | JPEG optimization |
| `attr` | Extended attribute support (`getfattr`, `setfattr`) |

## Manual Dependency Install

```bash
sudo apt-get install inotify-tools pngquant optipng jpegoptim attr
```

## Making Scripts Executable

```bash
chmod +x install.sh uninstall.sh
chmod +x scripts/screenshot-optimizer.sh
chmod +x scripts/optimize-existing.sh
chmod +x run-source-linux.sh
```

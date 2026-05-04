# System Dependencies

Required system packages for ubuntu-ss-resize. All installed via `apt` on Ubuntu/Debian.

## Runtime Dependencies

| Package | Binary | Purpose | Install |
|---------|--------|---------|---------|
| inotify-tools | `inotifywait` | Filesystem event monitoring | `sudo apt install inotify-tools` |
| pngquant | `pngquant` | Lossy PNG compression | `sudo apt install pngquant` |
| optipng | `optipng` | Lossless PNG optimization | `sudo apt install optipng` |
| jpegoptim | `jpegoptim` | JPEG optimization | `sudo apt install jpegoptim` |
| attr | `getfattr`, `setfattr` | Extended attribute support | `sudo apt install attr` |
| e2fsprogs | `debugfs` | Birth time restoration (ext4) | Pre-installed on Ubuntu |
| coreutils | `touch`, `stat`, `numfmt` | Timestamp restore, file stats | Pre-installed |
| bash | `bash` | Script runtime (4.0+) | Pre-installed |
| systemd | `systemctl` | Service management | Pre-installed on Ubuntu |

## macOS (Partial Support)

Batch optimization only (no inotifywait monitoring, no birth time restore).

| Package | Install |
|---------|---------|
| pngquant | `brew install pngquant` |
| optipng | `brew install optipng` |
| jpegoptim | `brew install jpegoptim` |

## One-Command Install (Linux)

```bash
sudo apt install inotify-tools pngquant optipng jpegoptim attr
```

## Verification

```bash
for cmd in inotifywait pngquant optipng jpegoptim getfattr setfattr debugfs numfmt; do
    command -v "$cmd" &>/dev/null && echo "OK: $cmd" || echo "MISSING: $cmd"
done
```

# FAQ

### Does this reduce image quality noticeably?

At the default 65-80% quality setting, most screenshots look identical to the original. UI screenshots (text, buttons, menus) compress extremely well. Photo-heavy screenshots show slightly more quality loss but still look good.

### Does it work with JPEG screenshots?

Yes. jpegoptim handles JPEG files with a max quality of 85%. WebP files are skipped since they're already efficient.

### Why does it need sudo?

Only for the `debugfs` command that restores filesystem birth times. Linux has no user-space API for modifying birth time. Everything else runs as your normal user.

### Does it work on btrfs/xfs/other filesystems?

The optimization works on any filesystem. Birth time restoration only works on ext4 (debugfs is ext4-specific). On other filesystems, files will be optimized but birth time won't be preserved.

### Can I change the watched directory?

Yes. Set the `SCREENSHOT_WATCH_DIR` environment variable in the systemd service file. See [INSTALLATION.md](INSTALLATION.md) for details.

### Will it re-optimize files I've already processed?

No. Each optimized file gets a `user.optimized` extended attribute. The script checks for this before processing.

### How do I optimize existing screenshots?

Run the batch optimizer:

```bash
~/.local/bin/optimize-existing-screenshots.sh
```

### Does the service start automatically on login?

Yes. The installer enables the systemd user service, which starts automatically when you log in.

### What happens if the service crashes?

The systemd service is configured to restart on failure. Check the log if something seems wrong:

```bash
tail -50 ~/.local/share/screenshot-optimizer.log
```

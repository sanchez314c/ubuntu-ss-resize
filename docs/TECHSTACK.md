# Technology Stack

| Technology | Version | Purpose |
|-----------|---------|---------|
| Bash | 4+ | Script execution, main logic |
| inotifywait | (inotify-tools) | Filesystem event monitoring for new screenshots |
| pngquant | 2.x | Lossy PNG compression (biggest size reduction) |
| optipng | 0.7.x | Lossless PNG optimization (additional compression) |
| jpegoptim | 1.5.x | JPEG optimization with quality control |
| debugfs | (e2fsprogs) | ext4 inode manipulation for birth time restoration |
| setfattr/getfattr | (attr) | Extended attribute read/write for optimization marking |
| systemd | user service | Service management, auto-start on login |
| touch | (coreutils) | Modification time restoration |

## Why These Tools?

- **pngquant**: Only tool that does lossy PNG compression. Achieves 40-70% size reduction that lossless tools can't match.
- **optipng**: Lossless compression pass after pngquant. Squeezes out additional bytes without quality loss.
- **debugfs**: The only way to modify birth time on a mounted ext4 filesystem. No user-space alternative exists in Linux.
- **inotifywait**: Efficient kernel-level filesystem monitoring. Zero CPU when idle, instant response to new files.
- **systemd user service**: No root needed for service management. Starts automatically on user login.

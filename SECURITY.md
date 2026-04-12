# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.2   | Yes       |
| 1.0.1   | Yes       |
| 1.0.0   | No        |

## Security Considerations

### Elevated Privileges

This tool uses `debugfs` (via sudo) to restore filesystem birth times. This is the only operation requiring elevated privileges. The `debugfs` command modifies raw inode data on the filesystem.

To limit exposure, configure passwordless sudo for only the specific commands needed:

```
username ALL=(ALL) NOPASSWD: /usr/sbin/debugfs
username ALL=(ALL) NOPASSWD: /usr/local/bin/drop-caches.sh
```

See [docs/CONFIGURATION.md](docs/CONFIGURATION.md) for how to create the wrapper script.

### File System Access

- The service only monitors and modifies files in the configured watch directory (default: `~/Pictures/Screenshots`)
- Extended attributes (`user.optimized`) are used to mark processed files
- Backup settings are not stored; original files are modified in place

### No Network Access

This tool operates entirely locally. No network connections, no data transmission, no external APIs.

## Reporting a Vulnerability

1. **Email**: software@jasonpaulmichaels.co
2. **GitHub**: Open a [security advisory](https://github.com/sanchez314c/ubuntu-ss-resize/security/advisories/new)

Response time: within 48 hours.

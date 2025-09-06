# Troubleshooting Guide

## Common Issues

### Service Won't Start

**Symptom:** `systemctl --user status screenshot-optimizer` shows failed state.

**Solutions:**

1. Check the log:
   ```bash
   journalctl --user -u screenshot-optimizer -n 50
   ```

2. Verify dependencies are installed:
   ```bash
   which inotifywait pngquant optipng jpegoptim
   ```

3. Ensure the watch directory exists:
   ```bash
   mkdir -p ~/Pictures/Screenshots
   ```

4. Test the script manually:
   ```bash
   ~/.local/bin/screenshot-optimizer.sh
   ```

### Screenshots Not Being Optimized

**Symptom:** New screenshots appear but aren't compressed.

**Solutions:**

1. Check if service is running:
   ```bash
   systemctl --user status screenshot-optimizer
   ```

2. Verify inotify is watching:
   ```bash
   ps aux | grep inotifywait
   ```

3. Check the log for errors:
   ```bash
   tail -50 ~/.local/share/screenshot-optimizer.log
   ```

4. Test with a manual file:
   ```bash
   touch ~/Pictures/Screenshots/test.png
   # Check log for activity
   ```

### Birth Time Not Being Preserved

**Symptom:** "Created" date in file manager still shows current time.

**Solutions:**

1. Verify debugfs is available:
   ```bash
   which debugfs
   ```

2. Check if sudo is working:
   ```bash
   sudo debugfs -V
   ```

3. Verify filesystem device detection:
   ```bash
   df ~/Pictures/Screenshots
   ```

4. Test debugfs manually:
   ```bash
   inode=$(stat -c %i ~/Pictures/Screenshots/somefile.png)
   sudo debugfs -R "stat <$inode>" /dev/yourdevice
   ```

5. Drop caches and recheck:
   ```bash
   sudo sh -c 'sync && echo 3 > /proc/sys/vm/drop_caches'
   stat ~/Pictures/Screenshots/somefile.png
   ```

### "Already Optimized" Skipping All Files

**Symptom:** Batch optimizer skips everything.

**Solution:** Clear the extended attributes:

```bash
cd ~/Pictures/Screenshots
for f in *.png; do
    setfattr -x user.optimized "$f" 2>/dev/null
done
```

### High CPU Usage

**Symptom:** System slows down when taking screenshots.

**Solutions:**

1. The service runs with low priority (nice 19), but you can lower it further:
   ```bash
   systemctl --user edit screenshot-optimizer.service
   ```
   Add under `[Service]`:
   ```
   CPUQuota=50%
   ```

2. Reduce optimization level in the script:
   - Change `optipng -o2` to `optipng -o1`

### Permission Denied Errors

**Symptom:** Log shows permission errors for debugfs.

**Solutions:**

1. Configure passwordless sudo (see CONFIGURATION.md)

2. Or disable timestamp preservation (comment out `restore_timestamps` call in the script)

### inotify Watch Limit Reached

**Symptom:** Service fails with "No space left on device" for inotify.

**Solution:** Increase the watch limit:

```bash
echo "fs.inotify.max_user_watches=524288" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

## Getting Help

1. Check the log file:
   ```bash
   cat ~/.local/share/screenshot-optimizer.log
   ```

2. Run the script in debug mode:
   ```bash
   bash -x ~/.local/bin/screenshot-optimizer.sh
   ```

3. Check system journal:
   ```bash
   journalctl --user -u screenshot-optimizer --since "1 hour ago"
   ```

4. File an issue on GitHub with:
   - Your Ubuntu version: `lsb_release -a`
   - Filesystem type: `df -T ~/Pictures/Screenshots`
   - Log output
   - Steps to reproduce

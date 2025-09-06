# Learnings

## Linux Has No User-Space Birth Time API

The biggest gotcha in this project. When pngquant "compresses" a PNG, it creates a new file, which resets the birth time (crtime) to now. Linux provides no syscall to set birth time. The only option is `debugfs`, which directly modifies the ext4 inode. This requires sudo and only works on ext4.

## Kernel Cache Must Be Dropped After debugfs

After `debugfs` modifies the inode, the kernel's in-memory inode cache still has the old birth time. You must `sync && echo 3 > /proc/sys/vm/drop_caches` to force the kernel to re-read the inode from disk. Without this, `stat` shows the old birth time until the cache expires naturally.

## inotifywait Needs a Delay After CLOSE_WRITE

Files aren't always fully flushed when CLOSE_WRITE fires. A 0.5 second sleep after the event prevents processing partially-written files. Without this, pngquant occasionally gets corrupt input.

## Extended Attributes Are the Best "Processed" Marker

Using a `.optimized` sidecar file or a database to track processed files adds complexity. Extended attributes (`user.optimized`) are attached directly to the file, survive renames and moves (on the same filesystem), and require no external state.

## pngquant + optipng is Better Than Either Alone

pngquant does lossy quantization (256 colors or fewer), which gives the big size reduction. optipng then does lossless recompression of the quantized PNG. Together they achieve 40-70% reduction. Either alone gets maybe 20-30%.

## Screenshot Filenames Contain Timestamps

GNOME names screenshots `Screenshot from YYYY-MM-DD HH-MM-SS.png`. This is more reliable than `stat` for the original capture time, since `stat` mtime can change if the file is copied before the optimizer runs.

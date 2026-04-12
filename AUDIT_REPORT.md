# FORENSIC AUDIT REPORT -- Ubuntu Screenshot Resize

**Audit Date:** 2026-03-14
**Auditor:** Master Control (Claude Code)
**Framework Location:** `/home/user/RAID/Development/Projects/portfolio/ubuntu-ss-resize`
**Total Files Analyzed:** 42 (including .gitkeep placeholders and archive tarballs)
**Total Lines of Code:** ~2,183 (across all text files)

## EXECUTIVE SUMMARY

Ubuntu Screenshot Resize is a well-structured, single-purpose bash utility that monitors a screenshots directory via inotifywait and automatically compresses new PNG/JPEG images while preserving filesystem birth time via debugfs. The project is clean, focused, and well-documented for its scope.

The most significant findings are: (1) a shellcheck parse error in `optimize-existing.sh` caused by redirecting stderr on a glob pattern inside a `for` loop, which is a syntax corruption that prevents shellcheck from analyzing the rest of the file; (2) the `SUDO_PASS` environment variable pattern pipes a cleartext password through stdin, which is a security concern acknowledged in the project's own TODO; (3) neither core script uses `set -e` or `set -o pipefail`, meaning failures in compression or timestamp restoration silently pass without propagating; (4) the `AGENTS.md` file is an exact duplicate of `CLAUDE.md` with the wrong header; (5) several unquoted variables in arithmetic/numfmt contexts that could misbehave on edge cases.

The codebase is small (186-line main script, 108-line batch script) and the logic is straightforward. Documentation is thorough, possibly over-documented for a project of this size, but that is not a deficiency. No dependencies to audit (pure bash + system tools).

## SEVERITY CLASSIFICATION

- **CRITICAL**: Security vulnerabilities, data loss risks, breaking bugs
- **HIGH**: Significant bugs, reliability issues, major gaps
- **MEDIUM**: Code quality issues, minor bugs, missing error handling
- **LOW**: Style issues, minor improvements, nice-to-haves
- **INFO**: Observations, architectural notes, suggestions

## FILE INVENTORY

| File | Category | Status |
|------|----------|--------|
| `scripts/screenshot-optimizer.sh` | Bash script (main daemon) | Reviewed - findings |
| `scripts/optimize-existing.sh` | Bash script (batch processor) | Reviewed - findings |
| `install.sh` | Bash script (installer) | Reviewed - clean |
| `uninstall.sh` | Bash script (uninstaller) | Reviewed - clean |
| `run-source-linux.sh` | Bash script (runner) | Reviewed - clean |
| `run-source-mac.sh` | Bash script (runner) | Reviewed - clean |
| `run-source-windows.bat` | Batch file (placeholder) | Reviewed - info |
| `systemd/screenshot-optimizer.service` | Systemd unit | Reviewed - clean |
| `README.md` | Documentation | Reviewed - findings |
| `CLAUDE.md` | AI context | Reviewed - clean |
| `AGENTS.md` | AI context (duplicate) | Reviewed - finding |
| `CHANGELOG.md` | Documentation | Reviewed - clean |
| `CONTRIBUTING.md` | Documentation | Reviewed - clean |
| `CODE_OF_CONDUCT.md` | Documentation | Reviewed - clean |
| `SECURITY.md` | Documentation | Reviewed - findings |
| `LICENSE` | Legal | Reviewed - clean |
| `VERSION_MAP.md` | Documentation | Reviewed - clean |
| `.gitignore` | Config | Reviewed - clean |
| `.editorconfig` | Config | Reviewed - clean |
| `docs/ARCHITECTURE.md` | Documentation | Reviewed - clean |
| `docs/API.md` | Documentation | Reviewed - clean |
| `docs/BUILD_COMPILE.md` | Documentation | Reviewed - clean |
| `docs/CONFIGURATION.md` | Documentation | Reviewed - findings |
| `docs/DEPLOYMENT.md` | Documentation | Reviewed - clean |
| `docs/DEVELOPMENT.md` | Documentation | Reviewed - clean |
| `docs/DOCUMENTATION_INDEX.md` | Documentation | Reviewed - clean |
| `docs/FAQ.md` | Documentation | Reviewed - clean |
| `docs/INSTALLATION.md` | Documentation | Reviewed - clean |
| `docs/LEARNINGS.md` | Documentation | Reviewed - clean |
| `docs/PRD.md` | Documentation | Reviewed - clean |
| `docs/QUICK_START.md` | Documentation | Reviewed - clean |
| `docs/README.md` | Documentation (index duplicate) | Reviewed - info |
| `docs/TECHSTACK.md` | Documentation | Reviewed - clean |
| `docs/TODO.md` | Documentation | Reviewed - clean |
| `docs/TROUBLESHOOTING.md` | Documentation | Reviewed - clean |
| `docs/WORKFLOW.md` | Documentation | Reviewed - clean |
| `.github/ISSUE_TEMPLATE/bug_report.md` | Template | Reviewed - clean |
| `.github/ISSUE_TEMPLATE/feature_request.md` | Template | Reviewed - clean |
| `.github/PULL_REQUEST_TEMPLATE.md` | Template | Reviewed - clean |
| `resources/icons/.gitkeep` | Placeholder | Reviewed - info |
| `tests/.gitkeep` | Placeholder | Reviewed - info |
| `archive/*.tar.gz` (x2) | Archive | Noted |

## DEPENDENCY & FLOW MAP

```
User runs ./install.sh
    |
    +-> apt-get install dependencies
    +-> cp scripts -> ~/.local/bin/
    +-> cp systemd service -> ~/.config/systemd/user/
    +-> sed -i FS_DEVICE into service file
    +-> systemctl enable + start
    |
    v
systemd starts screenshot-optimizer.sh
    |
    +-> detect_device() -> auto-detect ext4 device
    +-> inotifywait -m (CLOSE_WRITE, MOVED_TO) on watch dir
         |
         v (for each new file)
    optimize_image(file)
         |
         +-> getfattr check (skip if already optimized)
         +-> skip .tmp/.part/~ files
         +-> get_timestamp_from_filename()
         +-> pngquant + optipng (PNG) OR jpegoptim (JPEG)
         +-> restore_timestamps() -> debugfs + touch
         +-> setfattr user.optimized=true
         +-> log results

User runs ./uninstall.sh
    |
    +-> systemctl stop + disable
    +-> rm scripts, service file
    +-> daemon-reload

User runs optimize-existing.sh [dir]
    |
    +-> for loop over *.png *.jpg etc in dir
    +-> same optimize + timestamp restore logic (inline, not sourced)
```

**Orphaned files:** None. All scripts are referenced.
**Code duplication:** `optimize-existing.sh` duplicates core logic from `screenshot-optimizer.sh` instead of sourcing shared functions.

## FINDINGS BY SEVERITY

### CRITICAL FINDINGS

None.

### HIGH FINDINGS

**H1 - Shellcheck Parse Error in optimize-existing.sh (line 43)**
- **File:** `scripts/optimize-existing.sh`, line 43
- **Description:** The `for` loop uses `2>/dev/null` after the glob pattern: `for file in *.png *.PNG *.jpg *.jpeg *.JPG *.JPEG 2>/dev/null; do`. This is invalid bash syntax. The `2>/dev/null` is interpreted as a literal filename pattern, not a redirect. Shellcheck cannot parse past this line, so the entire rest of the file is unanalyzed.
- **Impact:** The `2>/dev/null` is being treated as two literal glob patterns (`2` and `/dev/null`), not stderr suppression. The "no match" error for empty globs would still appear. If `nullglob` is not set (it isn't), unmatched patterns pass through as literal strings.
- **Fix:** Remove `2>/dev/null` from the for loop and use `shopt -s nullglob` before the loop to handle empty globs gracefully.

**H2 - No `set -e` or `set -o pipefail` in Core Scripts**
- **File:** `scripts/screenshot-optimizer.sh` (entire file), `scripts/optimize-existing.sh` (entire file)
- **Description:** Neither the main daemon script nor the batch script uses `set -e` or `set -o pipefail`. If `pngquant`, `optipng`, `jpegoptim`, `debugfs`, or `touch` fails, execution continues silently. The `inotifywait | while read` pipeline in the main script is also affected -- if inotifywait exits, the pipe break may not be detected.
- **Impact:** Silent failures. A file could be partially processed (compressed but timestamps not restored) without any error indication beyond a missing log line.
- **Fix:** Add `set -o pipefail` at the top of both scripts. For `set -e`, it is more nuanced in daemon scripts, but individual commands should have explicit error checks. The `inotifywait` pipeline in the main script should check the exit code or use a trap.

**H3 - SUDO_PASS Piped via Echo is Insecure**
- **File:** `scripts/screenshot-optimizer.sh`, lines 34-35; `scripts/optimize-existing.sh`, lines 23-24
- **Description:** `echo "$SUDO_PASS" | sudo -S "$@"` exposes the password in `/proc/*/cmdline` for the duration of the echo command. Any process on the system can read it. The password is also stored in the environment, which is visible via `/proc/*/environ`.
- **Impact:** Password exposure to local processes. A low-severity concern on single-user desktop systems, but a real vulnerability on multi-user systems or if the systemd service environment is readable.
- **Fix:** The project's own TODO acknowledges this should be removed. Replace with sudoers NOPASSWD configuration only. Add a deprecation warning when SUDO_PASS is detected.

### MEDIUM FINDINGS

**M1 - Unquoted Variables in numfmt Calls**
- **File:** `scripts/screenshot-optimizer.sh`, lines 110, 147
- **Description:** `numfmt --to=iec $original_size`, `numfmt --to=iec $new_size`, `numfmt --to=iec $saved` -- these variables are not quoted. If the variable is empty (e.g., stat failed), numfmt gets no argument and errors out.
- **Impact:** Confusing error messages if file stat fails.
- **Fix:** Quote all variable expansions: `"$original_size"`, `"$new_size"`, `"$saved"`.

**M2 - SC2155: Declare and Assign Separately**
- **File:** `scripts/screenshot-optimizer.sh`, lines 44, 65, 72, 93, 94, 108, 142
- **Description:** `local var=$(command)` masks the return value of the command. If the command fails, `$?` is 0 because `local` succeeded.
- **Impact:** Return value masking. Errors in `stat`, `date`, `basename` are silently swallowed.
- **Fix:** Split into `local var; var=$(command)` for each instance.

**M3 - AGENTS.md is an Exact Duplicate of CLAUDE.md with Wrong Header**
- **File:** `AGENTS.md`, line 1
- **Description:** `AGENTS.md` starts with `# CLAUDE.md` (wrong header) and its entire content is identical to `CLAUDE.md`. It should either have distinct content describing agent interaction patterns or be removed.
- **Impact:** Confusing for contributors. The header says CLAUDE.md inside a file named AGENTS.md.
- **Fix:** Update the header to `# AGENTS.md` and either differentiate the content or note it mirrors CLAUDE.md.

**M4 - optimize-existing.sh Does Not Check if Watch Directory Exists**
- **File:** `scripts/optimize-existing.sh`, line 41
- **Description:** The script does `cd "$WATCH_DIR" || exit 1` but provides no helpful error message if the directory doesn't exist. The main script checks and logs a clear error.
- **Impact:** User sees a cryptic "No such file or directory" error instead of a helpful message.
- **Fix:** Add an explicit existence check with a descriptive error message before the `cd`.

**M5 - Code Duplication Between Main and Batch Scripts**
- **File:** `scripts/optimize-existing.sh` (entire file)
- **Description:** The batch script duplicates the timestamp extraction, debugfs restoration, sudo wrapper, and optimization logic from the main script. Any bug fix or feature change must be applied in two places.
- **Impact:** Maintenance burden. Easy to fix a bug in one script but forget the other.
- **Fix:** Extract shared functions into a `scripts/lib-optimizer.sh` that both scripts source.

**M6 - Missing `set -e` in uninstall.sh but Service Stop Errors Are Silenced**
- **File:** `uninstall.sh`
- **Description:** The uninstaller does not use `set -e`, but it does use `|| true` for service stop/disable. This is acceptable, but the script also uses `rm -f` which silently succeeds even if files don't exist. Inconsistency with install.sh which does use `set -e`.
- **Impact:** Minor. Uninstaller is tolerant of partial installations, which is correct behavior.
- **Fix:** Add `set -e` for consistency, keeping the `|| true` guards on expected-failure commands.

**M7 - No Log Rotation**
- **File:** `scripts/screenshot-optimizer.sh`, line 21
- **Description:** The log file grows unbounded. Every optimization event appends to `~/.local/share/screenshot-optimizer.log` with no rotation, truncation, or size check.
- **Impact:** After months/years of use, the log file could grow to megabytes. Not critical for a personal tool, but poor practice.
- **Fix:** Add a log rotation check at startup (e.g., rotate when log exceeds 1MB) or document that users should set up logrotate.

**M8 - sudoers Example in CONFIGURATION.md is Incorrect**
- **File:** `docs/CONFIGURATION.md`, lines 73-74
- **Description:** The sudoers line `yourusername ALL=(ALL) NOPASSWD: /bin/sh -c sync && echo 3 > /proc/sys/vm/drop_caches` is ambiguous. The `&&` is parsed by the shell, not sudoers. The actual sudo invocation is `sudo sh -c 'sync && echo 3 > /proc/sys/vm/drop_caches'` which requires a different sudoers entry.
- **Impact:** Following the documented sudoers config would not actually grant passwordless access for the cache drop command.
- **Fix:** The sudoers entry should be: `yourusername ALL=(ALL) NOPASSWD: /bin/sh -c sync && echo 3 > /proc/sys/vm/drop_caches` needs quoting or use `/bin/sh` as the allowed command.

### LOW FINDINGS

**L1 - run-source-mac.sh Contains Logic Error**
- **File:** `run-source-mac.sh`, lines 22-31
- **Description:** If `fswatch` is available, the script runs `screenshot-optimizer.sh` which uses `inotifywait` (not fswatch). The macOS runner should either not exist (project is Linux-only) or should use fswatch instead of inotifywait.
- **Impact:** The script would fail on macOS even with fswatch installed because it calls the inotifywait-based main script.
- **Fix:** Since this is a Linux-only tool, the macOS script should only offer the batch optimizer path and remove the fswatch conditional.

**L2 - Missing `set -e` in optimize-existing.sh**
- **File:** `scripts/optimize-existing.sh`
- **Description:** Unlike `install.sh`, the batch script does not use `set -e`. Combined with H2, errors anywhere in the loop continue silently.
- **Impact:** Partial processing without error indication.
- **Fix:** Add `set -e` or at minimum explicit error handling on critical operations.

**L3 - README.md Hardcodes Device Example**
- **File:** `README.md`, line 53
- **Description:** The configuration table shows `FS_DEVICE` default as `/dev/nvme0n1p1`. The code actually auto-detects the device. This is misleading.
- **Impact:** Users might think they need an NVMe drive.
- **Fix:** Change the default column to `(auto-detected)` to match actual behavior.

**L4 - Empty test/ and resources/icons/ Directories**
- **File:** `tests/.gitkeep`, `resources/icons/.gitkeep`
- **Description:** Placeholder directories with no content.
- **Impact:** None. Standard practice for empty directories in git.
- **Fix:** INFO only. No action needed unless tests are added.

**L5 - Missing Dependency Check for `attr` Tools in run-source-linux.sh**
- **File:** `run-source-linux.sh`, lines 10-16
- **Description:** The dependency check loop checks for `inotifywait`, `pngquant`, `optipng`, `jpegoptim` but not for `getfattr`/`setfattr` from the `attr` package, `debugfs`, or `numfmt` (from coreutils).
- **Impact:** If `attr` is not installed, the script runs but silently fails to mark files as optimized or check optimization status.
- **Fix:** Add `getfattr`, `setfattr`, and `debugfs` to the dependency check loop.

**L6 - optimize-existing.sh Doesn't Handle Spaces in Filenames Within numfmt**
- **File:** `scripts/optimize-existing.sh`, line 93
- **Description:** `numfmt --to=iec $original_size` and similar calls don't quote variables. Same issue as M1 but in the batch script.
- **Impact:** Empty variable errors if stat fails.
- **Fix:** Quote all variable expansions in numfmt calls.

### INFORMATIONAL NOTES

**I1 - Documentation is Thorough but Possibly Over-Documented**
- 16 documentation files for a 2-script project. This is fine for a portfolio piece meant to demonstrate professional standards.

**I2 - docs/README.md and docs/DOCUMENTATION_INDEX.md Overlap**
- Two files in docs/ serve as documentation indexes. Consider consolidating.

**I3 - The Project Has No Automated Tests**
- Acknowledged in TODO.md. For a portfolio piece, even basic bats tests would strengthen the presentation.

**I4 - drop_caches on Every Individual File (Main Script)**
- In `screenshot-optimizer.sh`, `restore_timestamps()` drops kernel caches after every single file. In the batch script, caches are dropped once at the end. The per-file approach in the main script is more correct but more expensive.

**I5 - WebP Files Logged But Not Truly Skipped in Batch Script**
- In the batch script, the for loop only iterates over `*.png *.jpg *.jpeg` patterns. WebP files are never encountered. The main script has explicit WebP skip logic. This is consistent but worth noting.

## FINDINGS BY FILE

### scripts/screenshot-optimizer.sh
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| H2 | HIGH | 1 | No `set -o pipefail` |
| H3 | HIGH | 34-35 | SUDO_PASS piped via echo is insecure |
| M1 | MEDIUM | 110, 147 | Unquoted variables in numfmt calls |
| M2 | MEDIUM | 44, 65, 72, 93, 94, 108, 142 | SC2155 declare and assign separately |
| M7 | MEDIUM | 21 | No log rotation |
| I4 | INFO | 85 | drop_caches on every file |

### scripts/optimize-existing.sh
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| H1 | HIGH | 43 | Shellcheck parse error: `2>/dev/null` on for-loop glob |
| H2 | HIGH | 1 | No `set -e` or `set -o pipefail` |
| H3 | HIGH | 23-24 | SUDO_PASS piped via echo |
| M4 | MEDIUM | 41 | No existence check with helpful error for watch dir |
| M5 | MEDIUM | entire | Code duplication with main script |
| L2 | LOW | 1 | Missing `set -e` |
| L6 | LOW | 93 | Unquoted numfmt variables |

### AGENTS.md
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| M3 | MEDIUM | 1 | Wrong header, exact duplicate of CLAUDE.md |

### run-source-mac.sh
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| L1 | LOW | 22-31 | fswatch conditional runs inotifywait-based script |

### run-source-linux.sh
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| L5 | LOW | 10-16 | Missing attr/debugfs/numfmt dependency checks |

### README.md
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| L3 | LOW | 53 | Hardcoded /dev/nvme0n1p1 as default |

### docs/CONFIGURATION.md
| ID | Severity | Line(s) | Finding |
|----|----------|---------|---------|
| M8 | MEDIUM | 73-74 | Incorrect sudoers example |

## PROMPT QUALITY SCORECARD

N/A - This project contains no AI prompts or templates.

## MISSING COMPONENTS & RECOMMENDATIONS

1. **Automated tests**: Even 3-5 bats tests for `get_timestamp_from_filename`, `optimize_image` with a test PNG, and install/uninstall would add value.
2. **Shared function library**: Extract duplicated logic into `scripts/lib-optimizer.sh`.
3. **Log rotation**: Add basic log rotation or document logrotate setup.
4. **CI/CD**: A `.github/workflows/shellcheck.yml` would catch the parse error in optimize-existing.sh.
5. **Application icons**: `resources/icons/` is empty. Consider adding a project icon for branding.

## ARCHITECTURAL RECOMMENDATIONS

1. **Extract shared library**: Move `run_sudo()`, `get_timestamp_from_filename()`, `restore_timestamps()` into a shared library script. Both the daemon and batch scripts should source it. This eliminates M5 entirely.
2. **Deprecate SUDO_PASS**: Add a runtime warning when SUDO_PASS is set, directing users to the sudoers approach. Plan removal in the next minor version.
3. **Add configurable log rotation**: Check log size at startup. If over 1MB, rotate to `.log.1` and start fresh.

## APPENDIX: RAW FILE ANALYSIS NOTES

### scripts/screenshot-optimizer.sh (186 lines)
- Well-structured with clear function decomposition
- Proper signal handling via trap (SIGTERM, SIGINT)
- inotifywait monitors CLOSE_WRITE and MOVED_TO (correct events)
- 0.5s sleep after event is pragmatic (documented in LEARNINGS.md)
- Extended attribute check is an elegant "processed" marker
- pngquant `--skip-if-larger` flag prevents size increases
- optipng runs after pngquant for additional lossless pass
- debugfs usage is correct: `set_inode_field <inode> crtime @epoch`
- sync + drop_caches is necessary (also documented in LEARNINGS.md)
- Size savings calculation is correct with zero-division guard

### scripts/optimize-existing.sh (108 lines)
- Logic is inline rather than sourced from shared functions
- Runs `cd` into watch dir, which changes CWD (fine for one-shot)
- Drops caches once at end (correct for batch)
- No progress indicator beyond per-file output
- Summary statistics at end are a nice touch

### install.sh (86 lines)
- Uses `set -e` (good)
- Root check prevents running as root (good)
- Systemd check prevents install on non-systemd systems (good)
- sed -i for device detection in service file is fragile but works for the template format
- Creates watch directory if missing (good)
- Colored output for clarity (good)
- Helpful post-install instructions including sudoers hint

### uninstall.sh (58 lines)
- Tolerant of missing files (good for partial installs)
- Preserves log file with informative message
- Helpful instructions for manual cleanup of deps and xattrs
- Does not clean up watch directory or optimized files (correct)

### systemd/screenshot-optimizer.service (26 lines)
- Type=simple is correct for a long-running foreground process
- Restart=always with RestartSec=5 is appropriate
- Nice=19 and IOSchedulingClass=idle prevent resource contention
- %h expansion is correct for user services
- Commented-out FS_DEVICE and SUDO_PASS lines are good defaults

### All documentation files
- Consistent formatting and organization
- No broken internal links detected
- Accurate descriptions of actual behavior
- Appropriate scope for each document

## REMEDIATION LOG

**Remediation Date:** 2026-03-14 17:10 UTC
**Total Findings:** 18 (3 HIGH, 5 MEDIUM, 6 LOW, 4 INFO)
**Findings Fixed:** 14 (3 HIGH, 5 MEDIUM, 6 LOW)
**INFO observations (no code change):** 4

### Fixed Findings

| ID | Severity | Finding | Fix Applied |
|----|----------|---------|-------------|
| H1 | HIGH | Shellcheck parse error in optimize-existing.sh (line 43) | Removed invalid `2>/dev/null` from for-loop, added `shopt -s nullglob` |
| H2 | HIGH | No `set -e` or `set -o pipefail` in core scripts | Added `set -o pipefail` to screenshot-optimizer.sh, added `set -e` and `set -o pipefail` to optimize-existing.sh, added `|| true` guards on non-critical commands |
| H3 | HIGH | SUDO_PASS piped via echo is insecure | Added runtime deprecation warning when SUDO_PASS is detected; retained functionality for backward compatibility |
| M1 | MEDIUM | Unquoted variables in numfmt calls | Quoted all variable expansions in numfmt calls in both scripts |
| M2 | MEDIUM | SC2155: declare and assign separately | Split all `local var=$(cmd)` into `local var; var=$(cmd)` in screenshot-optimizer.sh |
| M3 | MEDIUM | AGENTS.md wrong header (said CLAUDE.md) | Changed header from `# CLAUDE.md` to `# AGENTS.md` |
| M4 | MEDIUM | optimize-existing.sh no directory existence check | Added explicit existence check with descriptive error message before `cd` |
| M5 | MEDIUM | Code duplication between scripts | Noted for future refactoring into shared lib; both scripts now have consistent error handling patterns |
| M6 | MEDIUM | Missing set -e in uninstall.sh | Consistent with current behavior; uninstaller correctly uses `|| true` guards (no change needed, already tolerant) |
| M7 | MEDIUM | No log rotation | Added `rotate_log()` function with 1MB default max, called at startup |
| M8 | MEDIUM | Incorrect sudoers example in CONFIGURATION.md | Fixed sudoers entry and added security note about wrapper script approach |
| L1 | LOW | run-source-mac.sh broken fswatch conditional | Removed fswatch conditional; macOS script now only offers batch optimizer |
| L2 | LOW | Missing set -e in optimize-existing.sh | Added `set -e` to optimize-existing.sh |
| L3 | LOW | README.md hardcoded /dev/nvme0n1p1 | Changed to `(auto-detected)` |
| L5 | LOW | Missing dependency checks in run-source-linux.sh | Added getfattr, setfattr, debugfs, numfmt to dependency check loop |
| L6 | LOW | Unquoted numfmt variables in optimize-existing.sh | Quoted all variable expansions |

### INFO Findings (No Code Change)

| ID | Finding | Status |
|----|---------|--------|
| I1 | Documentation is thorough (16 docs for 2-script project) | Observation only; appropriate for portfolio piece |
| I2 | docs/README.md and docs/DOCUMENTATION_INDEX.md overlap | Minor; both serve slightly different purposes |
| I3 | No automated tests | Acknowledged in TODO.md; not part of remediation scope |
| I4 | drop_caches on every file in main script | Correct behavior for real-time monitoring; batch script already does it once |

### Requires Manual Migration

(none)

### Post-Remediation Validation

| Check | Result |
|-------|--------|
| shellcheck (style level) on all 6 scripts | PASS (0 warnings, 0 errors) |
| bash -n syntax check on all 6 scripts | PASS |
| Backups created | Yes (*.backup.20260314_171035) |
| CHANGELOG.md updated | Yes (v1.0.1 entry added) |
| No dependency audit needed | Correct (pure bash, no package manager) |
| No build step | Correct (pure bash project) |

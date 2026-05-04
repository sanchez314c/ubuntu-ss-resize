# Forensic Audit Report — Ubuntu Screenshot Resize

**Audit Date:** 2026-05-03
**Auditor:** Master Control (Claude Code)
**Version Audited:** 1.0.3
**Previous Audits:** 2026-03-14 (v1.0.0→1.0.1), 2026-04-07 (v1.0.1→1.0.2)

## Executive Summary

Ubuntu Screenshot Resize is a clean, focused bash utility. Monitors ~/Pictures/Screenshots via inotifywait, compresses PNG/JPEG, preserves ext4 birth time via debugfs inode manipulation. Two core scripts, systemd service, installer/uninstaller. 55 tests passing, shellcheck clean at style level.

Three pipeline runs have progressively hardened the codebase:
- v1.0.1: Fixed shellcheck parse error, added set -e/pipefail, quoted variables, added dep checks
- v1.0.2: Removed SUDO_PASS security vulnerability, added test suite (52 tests), added CI
- v1.0.3: Fixed TOCTOU race in batch processor, improved getfattr check, added device detection warnings, extended tests to 55

## Current State

| Metric | Value |
|--------|-------|
| Total scripts | 7 (.sh files) |
| Test coverage | 55 tests across 9 categories |
| ShellCheck | Clean at style level (all 7 scripts) |
| Security findings | 0 open (SUDO_PASS removed in v1.0.2) |
| Known bugs | 0 |

## All Historical Findings

### Resolved (v1.0.1 — 2026-03-14)

| ID | Severity | Finding | Resolution |
|----|----------|---------|------------|
| H1 | HIGH | Shellcheck parse error in optimize-existing.sh | Removed invalid `2>/dev/null` from for-loop, added `shopt -s nullglob` |
| H2 | HIGH | No `set -e`/`set -o pipefail` in core scripts | Added to both scripts with `|| true` guards on non-critical commands |
| M1 | MEDIUM | Unquoted variables in numfmt calls | Quoted all expansions |
| M2 | MEDIUM | SC2155 declare and assign separately | Split all `local var=$(cmd)` patterns |
| M3 | MEDIUM | AGENTS.md wrong header | Fixed header |
| M4 | MEDIUM | optimize-existing.sh no directory check | Added existence check with error message |
| M8 | MEDIUM | Incorrect sudoers example | Fixed with wrapper script docs |
| L1 | LOW | run-source-mac.sh broken fswatch conditional | Removed; macOS only offers batch optimizer |
| L3 | LOW | README.md hardcoded device | Changed to (auto-detected) |
| L5 | LOW | Missing dep checks in run-source-linux.sh | Added getfattr, setfattr, debugfs, numfmt |

### Resolved (v1.0.2 — 2026-04-07)

| ID | Severity | Finding | Resolution |
|----|----------|---------|------------|
| H3 | HIGH | SUDO_PASS piped via echo exposes password in /proc | Completely removed from all scripts and docs. sudoers NOPASSWD only. |
| — | MEDIUM | No automated tests | Created test suite: 52 tests across 7 categories |
| — | MEDIUM | No CI pipeline | Added .github/workflows/shellcheck.yml |
| — | LOW | Stale backup files in project root | Moved 7 to AI-Pre-Trash |
| — | LOW | Orphan .gitkeep in tests/ | Removed (directory has content) |

### Resolved (v1.0.3 — 2026-05-03)

| ID | Severity | Finding | Resolution |
|----|----------|---------|------------|
| — | HIGH | TOCTOU race: batch script aborts on file deletion mid-loop | Guarded all stat calls with `|| continue` / `|| 0` fallback |
| — | MEDIUM | Silent empty DEVICE: df failure = no birth time with no warning | Added explicit warning log in both scripts |
| — | MEDIUM | getfattr pipe+grep fragile xattr check | Replaced with direct exit code check (`&>/dev/null`) |
| — | LOW | Orphan docs/.gitkeep | Removed (directory has 17 files) |

### Open Findings

None.

### Accepted Risks

| Risk | Severity | Rationale |
|------|----------|-----------|
| Code duplication between daemon and batch scripts | LOW | Both scripts share optimization logic inline. Extracting a shared lib would be cleaner but adds complexity for a 2-script project. Accepted for simplicity. |
| drop_caches on every file in daemon | INFO | Correct behavior for real-time birth time visibility. Batch script already does it once at end. |
| Documentation volume (17 docs for 2 scripts) | INFO | Portfolio piece. Demonstrates professional documentation standards. |

## Architecture

```
systemd user service → screenshot-optimizer.sh → inotifywait loop
    ├── PNG: pngquant (lossy) → optipng (lossless)
    ├── JPEG: jpegoptim
    ├── Timestamps: debugfs crtime + touch mtime + drop caches
    └── Tracking: setfattr user.optimized=true

One-shot: optimize-existing.sh [dir]
    └── Same pipeline, for-loop over existing files
```

## Validation

| Check | Result |
|-------|--------|
| shellcheck -S style (7 scripts) | PASS |
| bash -n syntax (7 scripts) | PASS |
| Test suite (55 tests) | PASS |
| Permissions (all .sh +x) | PASS |
| No TODO/FIXME/HACK in source | PASS |
| No secrets in git history | PASS (verified Step 12) |

# Refactor Report

**Run date:** 2026-05-04
**Since:** 2026-05-03T01:30:02Z

---

## Files changed since last run (6 source files)

- mac/main.lua
- mac/comet-tab-switch.lua
- mac/helpers.lua
- mac/website-hotkeys.lua
- mac/karabiner-caps-to-enter.json
- mac/karabiner-ctrl-wasd-arrows.json

(Also changed: .claude/improve-lastrun, .claude/settings.local.json — not source files, skipped.)

---

## Fixes applied (1 edit)

### mac/main.lua:1
- **Before:** `-- Allow CLI/AppleScript communication` comment above `hs.allowAppleScript(true)`
- **After:** Comment removed.
- **Why it was a violation:** "What" comment — it restates what the API call already communicates by name. No non-obvious reasoning captured. Per CLAUDE.md: delete "what" comments.

---

## Findings: no other violations

Scanned all 6 source files against each convention:

| Convention | Findings |
|---|---|
| Functions under 50 lines | 0 violations — all functions are short (largest is `M.watcher` callback in comet-tab-switch.lua at ~20 lines) |
| Files under 400 lines | 0 violations — largest file is main.lua at 57 lines (post-edit: 56 lines) |
| No magic values | 0 violations — all numeric key codes extracted to named constants (KEY_LEFT_BRACKET etc.), all delays named (KEYSTROKE_DELAY), all hex flags named (LEFT_ALT etc.) |
| "What" comments removed | 1 removed (main.lua:1); all remaining comments explain non-obvious "why" |
| Immutable data | 0 violations — no mutation patterns present; hotkeys table is built once and iterated read-only |
| Deep nesting (>4 levels) | 0 violations — deepest nesting is 3 levels in comet-tab-switch.lua callback |
| Karabiner JSON: duplicate rules | 0 violations — caps-to-enter has 1 rule/1 manipulator; ctrl-wasd has 4 rules each with 1 manipulator; no duplicates |
| Karabiner JSON: valid structure | 0 violations — both files have valid `title`/`rules`/`manipulators` structure |
| eventtap callbacks narrow/focused | 0 violations — comet-tab-switch.lua callback handles only its key codes and returns immediately |

---

## Before/after scorecard

| Metric | Before | After |
|---|---|---|
| Files > 300 lines | 0 | 0 |
| Functions > 40 lines | 0 | 0 |
| Magic values | 0 | 0 |
| "What" comments | 1 | 0 |

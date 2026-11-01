# Learn Phase Report — 2026-05-04

Scope: last 7 days, 6 commits (d5e7e2b, 254141c, 9d44cd4, e5a0f9c, fa9083d, d4f8f56).

| Pattern | Category | Times Seen | Action Taken | File Path |
|---|---|---|---|---|
| Project CLAUDE.md described AutoHotkey/Windows but the active code is Hammerspoon Lua + Karabiner JSON on macOS — every commit this week touched `mac/*.lua` or `mac/karabiner-*.json` | convention-gap | 6 | Rewrote project CLAUDE.md to document the actual stack, the Hammerspoon-vs-Karabiner decision, eventtap lifetime, and Karabiner JSON conventions | /Users/jonathanchamberlin/repos/macros/.claude/CLAUDE.md |
| Karabiner rule ordering — more-specific manipulators must come before general ones in the same `rules` array (silent no-op otherwise). Pattern visible in `karabiner-grave-backspace.json` ("must come before the plain rule so it matches first"); same shape applies whenever modifier-prefix overrides bare-key rules | recurring-anti-pattern | 3+ Karabiner files (caps-to-enter, ctrl-wasd-arrows, desktop-switch, grave-backspace) | Created project rules file documenting rule ordering, canonical key_code names, file shape, and verification steps via Karabiner-EventViewer | /Users/jonathanchamberlin/repos/macros/.claude/rules/karabiner-rules.md |
| Hammerspoon Lua patterns — magic HID key codes need named constants, left/right modifier checks must go through `helpers.lua`, eventtaps need a held reference, comments should explain why-not-what. All four patterns appeared in commit e5a0f9c as fixes | convention-gap | 4 patterns across 3 files (comet-tab-switch.lua, helpers.lua, main.lua) | Created project rules file codifying the conventions so future scripts start with them rather than getting refactored later | /Users/jonathanchamberlin/repos/macros/.claude/rules/hammerspoon-lua.md |
| Hammerspoon eventtap can't fire system shortcuts while a physical modifier is held (the Karabiner-vs-Hammerspoon decision) | framework-misunderstanding | Already documented globally in commit e5a0f9c (visible in /Users/jonathanchamberlin/.claude/CLAUDE.md ## Gotchas, last bullet) | Verified still present; cross-referenced from new project rules so the project files point at the global Gotcha rather than restating it | /Users/jonathanchamberlin/.claude/CLAUDE.md (no change — already correct) |

## Notes

- Global CLAUDE.md ## Gotchas already contains the Hammerspoon eventtap modifier-merge gotcha (added in commit e5a0f9c). Confirmed in this session's system context — no duplication needed.
- Project did not previously have a `.claude/rules/` directory; created it alongside the two new rule files.
- Stale CLAUDE.md was the highest-leverage finding: every new commit this week was in `mac/` while the project doc described `windows/` — any agent starting cold would have been pointed at the wrong stack.

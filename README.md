# Macros

macOS shortcuts use Hammerspoon (`mac/main.lua`) and Karabiner-Elements (`mac/karabiner-*.json`).

| Trigger | Action |
|---------|--------|
| ``Option+` `` | Open Next Actions in Chrome |
| `Option+2` | Open Calendar in Chrome |
| `Option+3` | Open In Tray in Chrome |
| `Option+4` | Open Second Brain in Chrome |
| `Option+5` | Finder: .claude + Downloads + Repos |
| `Option+6` | Open GitHub Repositories in Chrome |
| `p` x4 (within 1s) | Types `commit and push` + Ctrl+Enter |
| `l` x4 (within 1s) | Types `git pull origin main` + Enter |
| `Right Option+[` | Previous tab |
| `Right Option+]` | Next tab |
| `Cmd+Space` | Close the active tab in Chrome, Comet or Safari (`Cmd+W`, once per press). Spotlight stays available elsewhere. |
| `Right Cmd+[` | Move tab left |
| `Right Cmd+]` | Move tab right |
| `Cmd+Option+R` | Toggle Meet recording (screen + mic + system audio) — see [mac/MEET-RECORDING-SETUP.md](mac/MEET-RECORDING-SETUP.md) for one-time audio setup |
| `jc` + space/enter | Jonathan Chamberlin |
| `eee` | jcham17x@gmail.com |
| `;;date` | Today's date (MM/dd/yy) |
| `hpa` / `HPA` | **hook point DM** — global message sequence; pauses for the person's name |
| `Cmd+C` (no selection) | Copies entire current line |

## Setup

### hook point DM

Click wherever you want to type and enter `hpa` (case insensitive).
The macro catches the final letter before macOS Text Replacement receives it,
removes the preceding `hp`, and pastes/sends the link message and
the inbound attraction message, preserving its line breaks. It then pastes `Actually {name}...` and waits. Replace
`{name}` with the person's name and press Enter to send it; the two final
questions are pasted and Enter is pressed automatically. Keep the text box focused until
the sequence finishes. Shift+Enter adds a newline without resuming.

Press Escape to cancel. Changing the window or app also cancels. The trigger
works globally, with no Instagram URL or accessibility text-field requirements.
Edit `{name}` before pressing Enter to resume. It runs in Hammerspoon alongside the existing
text expansions. Edit the message copy in [mac/hook-point-dm.lua](mac/hook-point-dm.lua).

Run the isolated sequence tests (no real messages are sent):
`hs -c 'dofile("/Users/jonathanchamberlin/repos/macros/tests/hook-point-dm-test.lua")'`.

### Install

1. Install [Hammerspoon](https://www.hammerspoon.org/)
2. Symlink: `ln -s /path/to/macros/mac/main.lua ~/.hammerspoon/init.lua`
3. For the close-tab shortcut, copy `mac/karabiner-close-tab.json` into `~/.config/karabiner/assets/complex_modifications/` and enable the rule in Karabiner-Elements → Complex Modifications → Add predefined rule.

Windows macros (AutoHotkey v2) are available in the `windows/` folder.

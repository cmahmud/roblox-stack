---
status: design prototype; final Studio matrix passed
---

# Ticket Deck v4 — Start here

> **Live Studio retest:** Use `Case Clicker - Ticket Deck v4 Final Playtest.rbxlx`. See [[Verification/Live Studio verification|the final Studio matrix and recording notes]]. The original pre-live notes are kept below for history.

Open **Case Clicker - Ticket Deck v4 Playtest.rbxlx** in Roblox Studio and choose Play. Unzip the download first. It is a separate local copy of the world; do not save over Build 11 or Ticket Deck v3.

- The jade key now sinks into a darker socket with a shaded face and perforated ticket edge. The seven navigation glyphs are bigger with condensed bold lettering underneath. There is no production economy or new gameplay.
- The wallet uses redrawn engraved Case-Bux notes, a perforated gold Tix stamp, and prominent compact numbers. The outlined username and gold RAP remain above the character.
- Tap the three dots on the wallet for **90%, 100%, 115%**, and try **Top center** versus **Docked**. Alt+W switches placements, M mutes the local cues, and Escape closes a preview. Settings are per play session only. Short landscape uses a docked wallet even if top is selected when there is not enough safe vertical space.
- Layout budgets: 900px nominal desktop width at 100%, maximum 1,010px. Tablet/phone landscape and portrait use their own caps, bottom/side reservations and density. Portrait and the narrowest landscape use a 4×2 layout rather than scaling the desktop dock. Narrower views abbreviate some captions to avoid clipping. Handles fractional presets as layout inputs, not as an absolute global scale.
- Motion uses one retargeted confirmation tween, not a stack of currency animations. At very large fixture balances an increment may not change the rounded compact display; the underlying integer still changes. Commands can inject values in Studio only, up to Luau's last exact integer. No server callbacks, currency writes, or persistence. Bundled Roblox sounds remain local.

## Verification
Verified Build 11 and v3 backups match their originals byte for byte. Assembly replaces only the prototype LocalScript; removing the replacement restores the exact v3 bytes. Compiled 31 scripts. The **offline** harness extracts the actual Luau layout and formatter, and passed 66 geometry cases across eleven viewport classes, three scale options and two wallet selections, plus seven formatter edge cases. It checks dock/viewport bounds, eight distinct disjoint hitboxes with at least a 48px layout box, wallet bounds and separation, cap, and number format. Raw results are under Verification. This does not verify rendered text, actual input, native focus/player list controls, or a recording.

| Stage | Result |
|---|---|
| 720p / 1080p / 1440p / 4K / ultrawide | Offline layout tests passed. Studio rendering and actual input pending. |
| Tablet and phone in both orientations | Offline layout tests passed for representative safe sizes, including a smaller phone profile. Device Simulator and native-control clearance pending. |
| Gameplay recording | Pending. The original v3 Studio session showed a save prompt and the remote controls could not safely dismiss it; did not overwrite it or start a second Studio process. |

Three independent direction/QA workers requested GPT-6.3 Astra (Persistent for responsive layout, Ultra for art and QA). Actual backend model and effort were not independently exposed. No external backend, purchased credits, gameplay or publishing.

## Next
Preserve any unsaved v3 changes with a separate Save to File As (or dismiss if the time-local changes are known disposable). Open the separate v4 file in one Studio instance. Verify the full Device Simulator matrix, native controls, real desktop and touch input, and record gameplay after that.


---
status: playable design prototype, not approved for production
world: Build 11
---

# Ticket Deck v3 — Start here

Open **Case Clicker - Ticket Deck v3 Playtest.rbxlx** in Roblox Studio and choose **Play**. In the ZIP, extract the .rbxlx before opening. The desktop and iPhone layouts run from the same place and no plugin is required to play.

- **Click for Case-Bux:** each confirmed click adds 10 mock Case-Bux. Press depth compresses the jade ticket and the display eases to the latest total, without queuing credit animations.
- **Move the wallet:** click the three-dot grip at the far right of the receipt, or use Alt+W. Compare docked above the jade key with upper right under Roblox’s safe inset.
- **Navigation:** the other seven buttons open animated preview trays. Tap the same button or the close control to dismiss. No cases, trades, shops, upgrades, marketplace or rebirth features are wired up.
- **Audio:** M toggles the prototype’s sounds. Uses two pitch/volume treatments of Roblox’s bundled volume_slider.ogg; no external asset IDs or asset uploads.
- **Overhead:** outlined real usernames and gold mock RAP, no rectangular backing. Display distance is capped and the tag is not AlwaysOnTop. Multi-client occlusion, crowding and physical phone hardware were not tested.

## Art decisions

The original eight-button Ticket Deck layout stays intact. Split the wallet into one perforated smoked pay stub with independent mint banknote art and gold Tix stamp. High-priority 26/23 desktop and 21/18 mobile numerals stay right aligned. Condensed Oswald labels leave room for the glyphs; smaller, quieter upright captions and fixed-width numbers avoid a cramped admin texture. Ten original native glyphs: pressing hand, expedition pack, clasped case, exchange arrows, awning, rank cheeks, auction tag, renewal loop, paired notes and punched ticket. No image dependencies. Native GPT Image explored original 24px-friendly banknote/ticket and enamel motifs; they were redrawn as editable native components rather than imported. Image backend revision was not exposed.

The deck base is 46% opaque with no background blur; individual faces higher and lit trim local. Active Cases and the other trays keep the world in view. Hover and press are separate from activation; reduced-motion honors GuiService and uses instantaneous state.

## Verified in Roblox Studio

- Original and verified byte-identical backup SHA-256: 403609ba4f88b240feaad3ff42c3c1a6d73ffa20046e459e8cca6d6db120b173. Playtest SHA-256 is in SHA256SUMS. Assembly verifies that removing the new script chunk reproduces the original bytes.
- Preview reopened in the same Studio instance. Desktop visibly rendered the username/RAP, all eight icons and controls, and counted to 10,040 with Tix 36. Initial Marketplace label crowded the border; the playtest copy uses narrower actual rendered type.
- iPhone 13 Device Simulator: landscape showed +10 and the Cases tray; portrait used Touch, then 20 taps across orientations from 10,000 to 10,200 with 36 Tix fixed. All seven trays opened and Rebirth closed when selected again. The alternate wallet placement was exercised. In the 388×762 portrait client, effective safe area was 388×704 and buttons were 87–88×54. Rotated client was 749×388, safe area 749×330, controls were 64–78×48. All eight visible navigation labels fit in both snapshots, based on Studio TextFits.
- Built-in sound reported loaded in the client; recorded output audibility and real-device mix were not verified. No multiplayer or physical hardware. One Studio instance, play stopped and simulator restored to default in Edit mode. The prior Pilot’s unsaved work was saved to a separate recovery copy, leaving its original untouched.

Sources: [Roblox Studio testing modes](https://create.roblox.com/docs/studio/testing-modes#device-simulation), [StudioDeviceSimulatorService](https://create.roblox.com/docs/reference/engine/classes/StudioDeviceSimulatorService), Concept A, the Visual Contract and former Ticket Deck boards. Applied the project’s layout, typeset, distill, animate and polish checks. Native GPT-6.3 Astra requested at Persistent for design critique and Ultra for icon and QA work; backend model and reasoning were not independently attested. Nothing uploaded or published to Roblox. No individual gameplay systems started.


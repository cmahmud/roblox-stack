# Case Clicker · Settings S1

**Separate local prototype after Cases Quantity R1. Review pending. No Trading or Marketplace work, no publishing, no entitlement purchases or persistence.**

## Owner scope

The existing gray gear opens one compact white faceted sheet. General groups Skip Animation, sale confirmations, incoming trade request preference and Auto-Sell. Interface groups scale, transparency and overhead RAP. Audio separates master, ambience and music, sound effects and other players' radios. Performance & Accessibility groups local graphics quality, shadows, particles, environmental effects and reduced motion.

Preserve already shipping HUD and wallet placement, unrelated screens and Rebirth protections. Avoid a second gear, loud new art, nested cards, disconnected toggles and tiny touch controls. Use established native typography, pastel colors and the shared faceted paper. On small viewports keep category labels, Close and Restore accessible, and scroll settings inside the sheet. Interface preview must not make the controls impossible to read or reach.

- Skip Animation uses the existing mock Shop pass entitlement and shared Cases setting, not Roblox commerce. Sale confirmation state is shared with “Don't ask again.” Rebirth always requires a fresh explicit confirmation.
- Auto-Sell is off by default. Both a permitted rarity and a per-copy RAP at or below the threshold are required. A protected/locked item must not qualify. Test with fixtures and clearly label previews; no inventory removal or wallet credit from the setting itself. Incoming requests and other-player radios have no production multiplayer behavior.
- Category resets affect only that category. Restore Defaults is a separate explicit confirmation; closing/cancelling has no effect. Keep accessible readable control surfaces regardless of world-facing transparency and preserve important platform motion preferences.

## Backup

The canonical Cases Quantity R1 `.rbxlx` and `Backups/Ticket Deck - Before Settings S1.rbxlx` are byte-identical, 84,637,752 bytes on distinct inodes. SHA-256: `940676091095fc6bfe8aa0a9eb858fa97a4857b92bf9e5ee1abb678b391d48c1`. A byte-verified pre-S1 AGENTS.md copy is in the same backup directory.

## Platform references

- [Roblox Sound Groups](https://create.roblox.com/docs/sound/groups): multiply channel gain without changing authored relative sound volumes.
- [GuiService client accessibility](https://create.roblox.com/docs/reference/engine/classes/GuiService): preserve the platform's Reduced Motion and device safe-area behavior.
- [Roblox ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter): local emission controls are not global render-performance claims.
- [Studio VirtualInput](https://create.roblox.com/docs/reference/engine/classes/VirtualInput): input driven in real Studio Play is documented distinctly from physical device verification.

## Historical references and design choices

See [[Historical Settings - Reference Evidence]]. The 2019 in-game Options crop is direct gameplay evidence for compact controls, separated radios/skip rows and a visible world. Its public chapter link is a search anchor, not a verified frame timestamp. Local video 8 (00:35) shows the right-end Options gear; video 9 at 00:18 shows the *Roblox* settings menu, not the game's. The 169 sampled frames from videos 6–9 may miss brief visits. Use the old grouping and footprint, not dark sheet or tiny hit targets. Virality UI Packs (pinned v0.9.0) were an inert, supplementary comparison only; no copied artwork/code. Impeccable distill/typeset/adapt/polish and LihFolk inset, type and drag checks informed the native sheet. No GPT Image art was needed for this control-focused surface.

## What is wired

- General tests show incoming trade requests would be allowed/suppressed but don't send a request or create a trade. The Settings and Cases switches share the same preview entitlement from the existing Shop. Legacy sale confirmation opt-out remains a shared session setting; Rebirth commit and confirmation paths are byte-identical.
- Auto-Sell requires explicit enable, a positive precise per-copy RAP limit and an explicit rarity set. The threshold is inclusive; both filters must match; locked/protected copies stay. Editing a rule disarms it so consent never transfers to a broader filter. The sample tests matching, high-value, unlisted-rarity and locked/protected items. Opening a case can label the rule outcome but never commits an automatic sale or credits a payout. No Trade/Market logic, new paid items, or Roblox requests.
- Interface previews scale and transparency immediately; Settings remains on a separately sized, legible sheet. The wallet placement control and Alt+W remain, and overhead RAP can hide while preserving usernames. Existing device-level reduced-motion settings still take precedence.
- Audio uses three local SoundGroup buses, each multiplied by Master. Grouped existing world/UI sounds and the in-panel samples respond live. Other-player radios have a local sample only, not live multiuser radio behavior. No changes to system volume, audio permissions, or authored sound balance.
- Graphics Auto/Low/Medium/High is a **Case Clicker effects preset**, not Roblox's system Graphics Quality. Separate controls apply to shadows, emitters/beams/trails, and clouds/post-processing. Atmospheric depth, legacy Fire/Smoke and unrelated world/weather scripts remain intact. No performance/FPS improvement is claimed.

## Detached verification

- Archived release SHA-256: `f608a6d58be5be4c41b01a9aa7441cbbd540ca52944d0de8dc52fb3fa3b759c5`; detached QA SHA-256: `5b9a938456ded237fb7754637944a1a28811349ed58e30171ab79b8110781c30`. Both ZIP archives verified against exact place bytes. XML is byte-identical outside the intended client script, and QA marker is excluded from release.
- Pinned rbx-headless 0.6.1 compiled all **45 scripts** in each build. **104,038 integrated checks per build** across two seeds, with four deliberate failure controls caught. Exact assembled coverage includes Shop-to-Settings pass sync, sale-confirm flag, all preview outcomes, no auto-sale wallet edits, native effect adapters in a synthetic host, keyboard focus and viewport stability, category/reset scoping and staged HUD values. UI unit tests used 22 synthetic layout sizes; they are not visual proof or physical-device tests.
- Independent pure model: 134,349 assertions on each of two runs (131,072 Auto-Sell cases per run); five deliberate defects detected including lock/rarity/threshold/re-arm/entitlement bypass. No backend/persistence happened during tests.
- Reused existing Case Clicker workers for native view, model, assembly, independent QA, historical critique and Studio capture. No new launch, silent fallback, T3Code routing, or purchased services. Actual per-worker model and effort telemetry was not exposed.

## Review entry point

Unzip the release and press Play → gray gear in the hotbar. Open Shop → Skip Animation → mock purchase preview to test the owned Skip flow without Robux. Auto-Sell's rule test is within General; audio samples are inside Audio. Use the detached QA zip for convenient Studio inspection, not as a replacement for the preserved Cases Quantity build. Settings changes last only for the current Play session.

## Official Roblox Studio Play

The recording uses the hash-verified S1 detached QA place in official Studio. Input was exercised in the actual game viewport. No place was saved in Studio; one Edit window is left open for Mahmud and the prior OBS selectors were restored. Desktop and phone clips exclude unrelated user activity and contain only captured game audio. No mock purchase was sent to Roblox.

- Desktop verified gray gear, locked Skip and successful mock Shop unlock, 90–115% HUD scale, transparency, RAP visibility, retained wallet placement, category reset, cancel/confirmed Restore Defaults, and a local Low FX preset. A Common item at the 100 RAP cap matched; locked, protected, above-cap and unlisted-rarity samples were kept. Nothing was sold and the wallet remained at 10,000. Incoming requests toggled in the local mock test.
- Audio: tested the same preview channels at Master 100→0→100. OBS source interval 56.68–60.38 seconds was digitally silent at Master 0; audible samples returned at 100. UI/SFX could be muted independently with World/Radio samples still playing. These are local preview signals, not live multiplayer-radio proof. Source waveforms were compared to exports.
- iPhone 17 Pro emulator: same compact gear in landscape, four-category tabs, Interface survives rotation, portrait scale and Master 67% live, explicit restore cancel and confirm, close/reopen at 100%. Both orientations contain actual original game cues. Physical-device keyboard and touch scrolling are unverified; the Audio list did not scroll reliably with the emulator inputs tried. The very bottom of the phone's **frame** is clipped by the Studio host in portrait, not the shown Settings recovery controls. One coarse desktop wheel sequence moved the world camera, whereas smaller in-panel increments scrolled normally. These remain review notes, not claims of physical-device parity.

### Recorded gameplay

- [Desktop](Studio%20Evidence/Settings%20S1%20-%20Desktop%20Gameplay.mp4): 63.350 s, 1920×1080 at 60 fps (3,801 decoded frames), original 48 kHz stereo game audio. SHA-256 `9a73607664e327f36635d82922dbb2dadf532ce4b96a31d36710eff390fc70be`. A higher-bitrate master is retained locally.
- [Phone emulator](Studio%20Evidence/Settings%20S1%20-%20Mobile%20Gameplay.mp4): 19.650 s, 1920×1080 at 60 fps (1,179 decoded frames), original 48 kHz stereo audio. SHA-256 `2592c5d6b6516aa1a209351447636931dbcff65498c4ac881bff847262f96566`.
- Recording cadence is a property of the exported media, not a claim of stable 60 FPS in the game. Both recordings are local mock gameplay, not production analytics or permission.

**Trading and Marketplace remain on hold pending owner review.**

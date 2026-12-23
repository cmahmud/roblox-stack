# Settings S1 — official Studio gameplay verification

Only final V3 detached QA place was used for the published-to-owner video cuts. QA SHA-256 `5b9a938456ded237fb7754637944a1a28811349ed58e30171ab79b8110781c30`. No project data was published or saved back from Studio.

## Native checks

- Default General: Skip blocked when unowned. Actual no-charge Shop Preview Ownership unlocked only that mock entitlement. Back in Settings, Skip could be enabled. Native shared Cases playback and sale-confirmation cross-surface synchronization were not separately re-exercised before capture handoff; rely on exact Luau regression evidence for those.
- Interface: HUD scale from 90% to 115%, maximum 60% background transparency, overhead RAP toggle and wallet position reacted live while the Settings surface itself stayed accessible. Confirmed category-only reset through its own dialog. Restore Defaults was also canceled and then confirmed, clearing the mock preview and restoring defaults without taking items/currency. No actual purchase or entitlement.
- Auto-Sell: initially off. Typed 100 RAP, opted in Common, and explicitly enabled a nonmutating preview. At exactly 100 RAP and selected rarity the effect was “would sell”; locked/protected, above-cap, and unlisted-rarity samples were kept. Wallet stayed 10,000. General mock incoming request could be allowed or blocked through the same toggle.
- Audio: Actual in-game SFX, environment, and radio channel sample controls exercised at Master 100%, 0%, then 100%. PCM at 56.7–60.35s of the desktop source is exactly zero while all three samples were triggered; post-restore sample peaks return to about −18 dBFS. The SFX reference transient matched baseline/after-master-restore at correlation 1.0/0.96694; independently turning SFX to zero removed its detectable transient (background maximum match 0.14784), then restored the same transient at 0.55679 with the world bed still audible. Radio is a local sample, not another player’s audio. No app output or system volume settings were changed.
- Performance: Actual Low visual profile switched off Shadows, Particles and Environmental effects in Settings; Reduced Motion toggle was exercised. This does not attest to a hardware/OS graphics override or performance improvement.
- iPhone 17 Pro emulator: landscape gear, tab inputs and original sounds; selecting Interface survived native rotation to portrait, where the scale control, Audio Master 67%, Restore Defaults Cancel/Confirm, and close/reopen gear were visible. Mobile list scrolling via remote wheel/touch-style drags was not independently confirmed. OS keyboard overlap remains a physical-phone follow-up. Fine desktop wheel moves inside the list scrolled without the single coarse remote wheel sequence that also shifted the world camera.

## Original recording and review media

App-window-only OBS used ScreenCaptureKit to capture Roblox Studio and a separate unmuted app-only audio source (no microphone). No other apps or Studio editor chrome are in review footage; only genuine gameplay frames appear. Raw 3024×1964/60 app video is cropped to device/game viewport then aspect-preserving padded to 1920×1080. Hard cuts remove idle intervals; original audio follows each action. Interactions after recorded handoff are not included in the exports. 60 Hz applies to decoded review MP4 cadence, not a performance benchmark. Desktop chat copy compresses video below 19 MiB; full-size master also exists.

### Desktop
63.350s, 3,801 verified frames at 1920×1080/60, 17,924,012 bytes. SHA-256 `9a73607664e327f36635d82922dbb2dadf532ce4b96a31d36710eff390fc70be`. Original 48 kHz stereo; minimum action-segment source-envelope correlation 0.998809.

- 00.00–06.60s: Gear entry; Skip is blocked without ownership; immediate 90–115% HUD scale.
- 06.60–12.50s: Transparency, overhead RAP, docked wallet and category reset.
- 12.50–16.80s: SFX, world, and radio in-game samples at full master volume.
- 16.80–29.85s: Master 0 silences samples, then restoring Master 100 makes them audible again.
- 29.85–36.50s: SFX 0 blocks only its sample; other channels still play; restore SFX.
- 36.50–39.65s: Type 100 as the maximum per-copy RAP.
- 39.65–43.15s: Allow Common; explicit no-sales Auto-Sell preview consent.
- 43.15–48.75s: Sample matches exact cap AND rarity; locked/protected/over-cap/unlisted are kept and wallet unchanged.
- 48.75–53.65s: Cancel and confirm Restore Defaults; previews return to default; Performance tab.
- 53.65–56.85s: Performance Low preset switches off decorative effects.
- 56.85–63.35s: Mock Shop no-charge Preview ownership and Settings Skip activation.

### Mobile
19.650s, 1,179 verified frames at 1920×1080/60, 11,767,668 bytes. SHA-256 `2592c5d6b6516aa1a209351447636931dbcff65498c4ac881bff847262f96566`. Original 48 kHz stereo; minimum action-segment source-envelope correlation 1.000000.

- 00.00–02.20s: iPhone 17 Pro landscape: unobstructed dock gear opens Settings.
- 02.20–04.05s: Landscape: switch tabs with original interaction cues.
- 04.05–04.60s: Landscape Interface before native rotation.
- 04.60–06.40s: Portrait after rotation retains Interface, with all four tabs and dock separate.
- 06.40–08.75s: Portrait scale control and Audio navigation.
- 08.75–12.10s: Portrait master slider adjustment to 67%.
- 12.10–14.35s: Restore defaults opens a separate portrait confirmation.
- 14.35–19.65s: Cancel then confirm defaults; return to General and reopen using the gear.

Keep `reviewed-plan.json`, `*-integrity.json`, `*-audio-origin.json`, `Desktop-mix-comparison.json` and `Desktop-SFX-match.json` with the evidence. Focused viewport stills are `S1-*.jpg`.

Play stopped in the original single detached Studio window, left open in Edit for the owner. OBS closed and previous profile/scene selectors were restored and verified. Neither QA place nor original build was saved by this operator.

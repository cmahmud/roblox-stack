# Accessory Catalogue A1 — Native Studio capture evidence

Actual local Roblox Studio 0.751.0.7511587 Play on macOS, final detached V4 build SHA-256 `ff4a7e04945552b9407c93ae0f944b1e4233fe2c1db1e100aa1ede7b0a09f04b`. No command-bar trust setting modification, no save or publish. One Studio instance, device restored to Current and OBS exited with prior profile/scene selection verified restored. The earlier V3 smoke was not mixed into release footage.

| MP4 | Duration / decoded frames | Bytes | Original audio peak | SHA-256 |
|---|---:|---:|---:|---|
| Accessory Catalogue A1 - Desktop Gameplay.mp4 | 41.200 s / 2,472 | 15,907,661 | −19.12 dBFS | b7a62e213cda996f56dcea3698f5e931a627c18da7e8accba3729e5abe33df0d |
| Accessory Catalogue A1 - Mobile Gameplay.mp4 | 43.600 s / 2,616 | 16,674,645 | −16.45 dBFS | ef2be171a1a1c7cf84dc1812be5c12985c9aedb9f10f33055ff2f6ea40a8d78e |

Both 1920×1080, all decoded timestamp intervals exactly at 60 fps; **capture cadence is not measured live-render fps**. Sources were Roblox Studio only via ScreenCaptureKit app sources, audio app-only and native OBS capture, stereo AAC 48 kHz cut/muxed without dubbing or retiming. Game viewport pixels only in the final crop; editor chrome, other applications and OS menu omitted. The authentic reveal/rolling audio remains in the clips; volume was not changed for capture.

## Desktop

- 00:00–00:11: 22 playable local records, page navigation, R6/R15 **local attachment fixtures** for Marshlight Mask and the original-record RAP, not platform inventory or production avatar attachment.
- 00:11–00:16: Blackglass search to original protected Unobtainable gear, 25,000 provisional RAP; no Roblox Catalog gear/asset ID or functionality.
- 00:16–00:30: Seven Cases buttons remain; Uncommon quantity opens for 75, mock wallet 10,000→9,925, physical unlock/reel and Brasswing Mantle ×1 receipt with 750 provisional RAP.
- 00:30–00:33: Existing mock Equip/Keep controls exercised; this does not add a separate player cosmetic or change their real avatar.
- 00:33–00:41: Auto-Sell stays mock-only: at 100 RAP with Common selected, exactly-at-cap match would sell; locked/protected, above-cap and unlisted items stay; 9,925 balance unchanged during preview.

## Mobile

- 00:00–00:13: iPhone 17 Pro **Studio emulator** portrait. Four-column Inventory, direct Catalogue List, Blackglass, R6 switch and Glacier Forkhorns search.
- 00:13–00:25: selection persists through landscape rotation; R15 fixture, typed Quaykeeper Tablet cosmetic gear; close returns to Inventory. The emulated search keyboard was visible in both orientations and host paste/input updated results. No physical phone, hardware keyboard behavior or platform-wide touch behavior was verified.
- 00:25–00:44: native Case-Bux click demo +30, Uncommon 75 mock debit to 9,880, cost confirmation and live opening. Harbor Cap ×1 with 35 provisional RAP triggers “Auto-Sell preview: would sell”; no sale or payout, Keep remains active and works.

## Visual triage

- Desktop Blackglass Signal fixture cuts the left edge of the handheld lantern and its dark R15 note is hard to read on the charcoal background. The Inventory tile remains readable, and portrait Blackglass fixture shows the lantern within the crop (annotation contrast remains low). Preserve the black Unobtainable styling and adjust framing/contrast only.
- Glacier Forkhorns tips touch the preview top in portrait/landscape. Quaykeeper tablet remained visibly in frame in tested landscape.
- Catalogue interaction coverage is representative, not a full sweep of every viewport/scale/row, nor evidence of multiplayer compatibility, robust performance, publication rights or real equip. Earlier memory snapshot was approximately 3.47 GiB RSS with Studio open and V3 unloaded; no controlled A/B measurement across current UI states, so don't attribute memory/frames to A1.
- Both contact sheets and stills derive from the two release-grade cropped MP4s. `Desktop-export.json` / `Mobile-export.json` document exact source trims, and integrity JSONs document exact sample cadence and audio levels.

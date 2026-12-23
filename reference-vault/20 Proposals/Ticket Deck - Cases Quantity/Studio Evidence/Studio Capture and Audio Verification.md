# Cases Quantity R1 — official Studio gameplay captures

Recorded on the Mac in official Roblox Studio Play mode, using only the detached QA copies. Desktop used the current-device viewport and mobile the iPhone 17 Pro device emulator with real emulator control input. No synthesized gameplay, overlay, re-timing, narration, music, replacement audio, or scripts inserted into the recording.

The original application-only ScreenCaptureKit/OBS source was captured at 3024×1964/60 with 48 kHz stereo. Exports crop to Studio’s game viewport or emulated device and cut out idle intervals. Framing/padding standardizes review copies to 1920×1080 without distorting aspect ratios. The desktop review copy was video-compressed below 19 MiB with the original AAC track preserved; the full-quality desktop master remains alongside it. Output frame cadence is not a claim that the underlying Roblox simulation ran at 60 FPS.

## Delivery files

- **Cases Quantity R1 - Desktop Gameplay.mp4**: 35.600s, 1920×1080/60, 2,136 decoded frames at exact 60-Hz output cadence, 16,996,591 bytes, SHA-256 `654562aee92c27da0d51d6cb17931690a68cef4fcd98eced07cf2a7bde51de98`. Original stereo audio peak -19.13 dBFS; minimum measured action-segment envelope correlation to source 0.999859.

- **Cases Quantity R1 - Mobile Gameplay.mp4**: 14.700s, 1920×1080/60, 882 decoded frames at exact 60-Hz output cadence, 12,868,379 bytes, SHA-256 `5d6b09fdabe197b6508185857b4b08d1ba3a055442813451092ef4f60b729924`. Original stereo audio peak -20.97 dBFS; minimum measured action-segment envelope correlation to source 1.000000.

## Verified clips

| Device | MP4 time | Studio behavior |
|---|---:|---|
| Desktop | 00.00–02.55s | Opening quantity picker at level cap 8 |
| Desktop | 02.55–04.80s | Plus/minus adjusts the quantity and total |
| Desktop | 04.80–07.15s | Typed 9 exceeds level cap, opening disabled |
| Desktop | 07.15–12.45s | Type 2 and run the actual normal physical unlock, reel and one ×2 reward |
| Desktop | 12.45–19.05s | Protected sale of the stack, in-place SOLD +70, then normal Open Again ×2 |
| Desktop | 19.05–27.20s | MAX ×8 costs 200; single-stack reward; unaffordable Open Again retains selection and falls back to picker |
| Desktop | 27.20–29.55s | Cancel fallback and return to the unchanged receipt |
| Desktop | 29.55–30.90s | Separate pre-seeded fixture: 1.5B eligible wealth, 36 Tix, +1 whole planned |
| Desktop | 30.90–32.55s | Rebirth confirmation quotes exact +1.5 Tix earned |
| Desktop | 32.55–35.60s | Real Studio reward: +1.5 Tix earned and +1 whole Tix available now, 36→37 |
| Phone portrait | 00.00–01.65s | Register → level-8-capped quantity picker in iPhone 17 Pro portrait |
| Phone portrait | 01.65–04.80s | Quantity plus → instant Skip opening, one ×2 reward (110 combined RAP) |
| Phone portrait | 04.80–09.40s | Whole-stack sale and repeated instant Open Again at ×2 |
| Phone landscape | 09.40–11.15s | Switch to landscape; same receipt remains |
| Phone landscape | 11.15–14.70s | Landscape Open Again at ×2 and whole-stack sale |

## Reproducible setup and limitations

- Cases: detached final V2 QA file `Cases Quantity - QA.rbxlx`, SHA-256 `5a49dcc87dd76672d4ce2ac0aa4f30f38c57d6dd4a018f27a9f50319177c9d97`. Level cap 8 and mock wallets; Common 25 each. Desktop repeatedly opened a normal Common receipt; mobile enabled persistent mock Skip from Cases. The sold receipt retained its action row as designed. In case of insufficient repeat funds, the picker opens at the prior amount instead of silently downshifting; cancel returns to the same receipt.
- Rebirth: one separate demo fixture `Cases Quantity - Rebirth Demo.rbxlx`, SHA-256 `10ce4898acc163d5330831eaaa7aea74ea30641612ba352d360b9a40ed1d9a85`, seeded 1.25B wallet + 250M eligible unlocked RAP and 36 Tix. The official desktop Play run showed +1.5 Tix earned, +1 new whole Tix, and 37 Tix HUD. A second fractional carry is not part of this recording.
- Typing and touch-sized interaction were demonstrated in Studio and its emulator. Native phone OS keyboard inset behavior still requires a physical-phone check; desktop source gives a visual estimate, not device-level performance measurement.
- Visual purpose screenshots staged as `Q1-*.jpg`. `reviewed-plan.json` points to original moments; each `*-integrity.json` and `*-audio-origin.json` is machine-verifiable. The phone rotation itself was cut; the settled same receipt is visible in landscape.
- Both OBS and Roblox Studio exited, with only one Studio instance used and no detached QA place changes saved. OBS restored preceding profile/scene selectors; no microphone, streaming, project publishing, or asset uploads.

# Figma → native Roblox UI: Studio qualification
2026-12-15 UTC · **Workflow qualified on the isolated Signal Sample only. Build 11 unchanged.**

## Inputs and outputs
- Figma source: [Signal Sample](https://example.com/private-link-removed), Syndrid Education. Keep as a noncommercial learning fixture, not a production design source.
- Only the local scratch SignalSample.rbxlx ran. SHA-256 `2ad2729f030aacf724ba3bf961ed2d1ab796d2086defde9a053410466f68cc0c` before and after. Scratch source was verified against the two approved scripts. One Studio instance; its Play sessions stopped and device settings restored.
- Native Studio Device Simulator ran Desktop (1440×900), iPad 6 portrait (768×1024) and iPhone 13 portrait (390×844 full canvas; 390×763 visible viewport). Real desktop test reported MouseButton1 and simulated mobile taps reported Touch. Each activated, reset and activated under the sample's reduced-motion override once. Physical phone hardware and system reduced-motion preference were not tested.
- Native card/button size and origin matched declared Figma geometry (0 px measured difference in test boxes) and all text fit. Card positions (x/y/w/h): 510/340/420/220; 174/402/420/220; 20/312/350/220, respectively.
- Motion: 160 ms design target. Final colors in sampled frames approximately 133–150 ms after the first observed updated frame; these are sampled spans, not exact end-to-end duration. Reduced-motion override delivered the end state in one observed sample (0–0.1 ms in the listener).
- Phone portrait initially missed input by the CoreUI offset when full-canvas and input coordinates were mixed. Correcting the test coordinate mapping produced verified Touch events without changing the sample. Production must handle actual safe areas and real movement controls; this scratch sample intentionally has no insets.
- Visual match is not pixel perfect: raster phone comparison found Studio title ink about 167 px versus Figma 192 px; description about 122 versus 139 px; rest button caption about 68 versus 78 px; ink baseline about 1–2 px lower. Compare actual glyph bounds and baseline before selecting production typography, rather than copying nominal TextSize.
- No production UI/gameplay, Studio publishing or monetization. No Ed-plan assets in the new HUD draft.
- Reference: [Roblox Studio testing modes](https://create.roblox.com/docs/studio/testing-modes#device-simulation). Raw JSON and rest/active Studio captures in the adjacent `Studio device proof` folder. Earlier normal viewport + 320×568 fixed-panel capture is a separate desktop check, not device touch evidence.

## In-memory phone typography calibration
Kicker/title/body/button nominal sizes 12/30/16/16 → 13/34/18/18 in the test client only. Approximate normalized title ink width 166.5→188.4 px versus Figma 192; rest body 121.9→136.8 px versus Figma 139. Text still fit and simulated Touch passed. Flat-color samples differed by no more than 1 RGB level per channel across profiles. No change saved to the place. Do not generalize this correction factor to other fonts, weights or device scales. The adjacent proof folder preserves input and capture evidence.

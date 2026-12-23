# Inventory I2 · Independent QA

**Target:** integrated HUD client SHA-256 `15c59495de6c09022e1d82f51211bda5476cf471772c00ab8170d36aad7d59e7`. These checks ran locally in rbx-headless against an empty synthetic fixture, not the game world. The eligible Inventory controller, local model, HUD and Cases source are exercised through fake GUI objects and event dispatch. The tests don't certify engine rendering, audio capture, native keyboard/focus, physical phone touch or performance on-device.

## Regressions caught before this build

- I1 failed the stress-row and editable-quantity checks as expected. An intermediate build hid RAP during search on a narrow landscape display, dropped the Back control to 46 px in a 507 × 210 window, and shrank tiles to 69 px in an exceptionally short 2170 × 410 desktop strip. All three reproduced independently. The updated header, action rail and short-window layout passed the replay.

## Results

| Check | Finding |
|---|---|
| Geometry | 13 safe rectangles × 90/100/115% × 2 wallet positions = 78 configurations. No tested CoreGui overlap. No early sale in 78 simulated attempts before arming. Another 51 irregular aspect/scale combinations passed the layout stress probe. |
| Density | 10 columns on standard 720p to 4K desktop; 10/10/9 at 1094 × 559. At 100% the tested phone used 4 in portrait and 5 in landscape. Smallest tile in the primary suite: 82 px. |
| Accessory framing | 271 inspected part projections (visible samples per represented tier). On the larger axis, estimated silhouette occupancy was 88.7%–91.0% of the **accessory slot**, not the whole card. No sample clipped. This is a camera projection of blocks and tessellated curved shapes, not screenshots or glyph measurement. |
| Long collection | 336 distinct stack IDs (7 local silhouettes and color variants) reached on **each** of 720p, 4K, tablet P/L and phone P/L. Across 188 sampled scroll stops, the observed pool peaked at 50 cards in the tested profiles. Checked item labels, quantities, lock/equip, Unobtainable contrast polarity and stale releases on recycled rows. |
| Effects | 1925 active foil movement probes; 648 visible reduced-motion and 435 offscreen probes remained stationary. No extra RenderStepped handler after empty search or close. The mock runner uses the gradient fallback, not an uploaded texture. |
| Sale safeguards | 17 invalid strings per desktop / portrait / landscape. Tested exact amount editing, ± / All, no sale on keyboard Done or cancel, stale buttons, reflow, saved confirmation preference for the Play session, single-row bulk amount editing, protected stacks in mixed selection and Settings restoration. |
| Large numbers | In each stress fixture, 987,654,321,097 copies sold from 987,654,321,098; one remained. A 1.8QD single-item sale, followed by selecting all, left 21 locked stacks before deliberate unlock and a final empty view. No balance credits. |
| Regression | All eight rarity filters, six sorts, multi-term literal search, no-result reset, equipment marks, 624 dock placements, 156 Settings toggles, 468 stale Cases controls, 2,106 wallet amount combinations. Sound playback calls were gated correctly in 26 muted and 52 enabled sequences; no claim about captured audibility. |

**Safe rectangles:** 1279 × 662, 1918 × 1022, 2558 × 1382, 3837 × 2102, 3440 × 1381, 767 × 964, 1023 × 709, 389 × 704, 749 × 331, 319 × 428, 473 × 261, 1094 × 559 and 1094 × 416. See [[I2 detached checks.json]] for per-suite values. The replay package contains 19 generated Luau scripts and source-bound results. To reproduce an individual script run the pinned simulator locally with `--empty --jobs 1 --timeout 45 --heap-mib 224 --json <fixture.luau>` in a separate scratch directory.

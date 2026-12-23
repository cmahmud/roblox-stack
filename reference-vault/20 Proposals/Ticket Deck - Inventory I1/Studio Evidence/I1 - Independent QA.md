# Inventory I1 · Independent checks

**Scope.** The tests exercise the assembled local HUD, Cases and mock Inventory code on an empty, isolated Luau runner. The system models signals, component rectangles, draw order by ancestry, timer advances, and sound calls. It skips world logic, the character billboard, Studio-only mesh loading and real-time tweens. This is not emulation of the full renderer, a physical phone test, or validation of a real wallet.

## Findings corrected before the final test

- The typed search field reached **−20 px** in compact landscape. The revised header gives it at least **78 px** in the tested matrix. At narrow widths the running RAP readout gives way to the query, then reappears after clearing it.
- The tablet landscape gallery crossed the estimated thumbstick area by 15 px. The revised left edge is **210 px** at 1023 × 709 safe area, clear of the tested 206 px end.
- On four touch layouts, the previous Sell target and the confirmation target overlapped. Final single-sale geometry has no such overlap in the matrix, and early confirmation events were rejected in all 78 variants.
- The R8 baseline failed the negative control that rejects a one-use Skip during opening. I1 retained the separate automatic-opening toggle and had no in-flight Skip.

## Final regression evidence

| Area | Result |
|:--|:--|
| Layout | 13 safe-area profiles × 90/100/115% × two wallet positions. All 624 dock placements and 156 Settings changes passed. |
| Collection | 1,638 tile layout and accessory-fill checks. Smallest tile side 88 px. All 78 collections brought the last item into view in the scroll simulation. No measured panel overlap with the test CoreGui rectangles. |
| Interaction | Desktop, phone portrait and landscape separately exercised search, reset, 4 sorts, 7 rarity filters, lock and equip, quantity edits, stale controls, mixed bulk sales, lock-only selection, empty state, and shared opt-out in both directions. |
| Lock safety | 441 ordered stack pairs, 126 locked row checks, 2,205 forged/foreign/duplicate/expired quote attempts, and 189 quantity boundaries. All checks passed. |
| Cases | 468 ordinary-path receipts, 78 protected sale settings cycles, 468 stale controls in the preference test, 871 immediate rewards including 793 in-place repeats without a clock advance. |
| Number formatting | 2,106 layout samples, covering 27 amounts per configuration. The wallet displayed the same abbreviations in both values. |
| Reward framing | Projected actual fixture part corners, cylinder rings and sphere samples through the UI camera. Across 1,638 reward/confirm/cancel views, no crop and no checkbox overlap. Full rewards used 89.6–90.3% of the band height. R8 wide-item baselines: shades 42.7%, visor 45.6%, winged mantle 40.3%. No clip detected in 4,374 sampled settling frames. |
| Effects | 26 muted and 52 sound-on Inventory sequences checked playback call gating only. Studio captures, not these calls, establish rendered appearance and sound. |

**Profiles:** 1279 × 662, 1918 × 1022, 2558 × 1382, 3837 × 2102, 3440 × 1381, 767 × 964, 1023 × 709, 389 × 704, 749 × 331, 319 × 428, 473 × 261, 1094 × 559, 1094 × 416. Data are safe-area pixels, not device panel resolutions. Text wrapping, native overlays and hit targets on physical phones require real-device review.

**Source SHA-256**: `e51d2e3c4e65b8c13de8e38d466f79da2d2c591c4a4876dcc933386b090b7a19`. See [[I1 detached checks.json]] for source-bound runner output. This is a visual prototype only. No persistence, payments, external assets or backend tests.

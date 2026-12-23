# R8 · Independent review

16 December 2026 · Isolated mock UI, reviewed against the assembled candidate. No new place changes or effects on a real wallet.

**Result:** The persistent Skip Animation switch bypasses both the physical and spinning stages. The separate one-shot Skip remains functional on normal openings. Repeated Open Again actions keep a single reward card on screen, including through changes in quantity. The portrait button uses **OPEN** rather than **OPEN AGAIN** below 96 logical pixels; this is intentional, not clipped text.

## Studio Play evidence

| Raw take (local time) | Normal route | Instant route | Frame check |
| --- | --- | --- | --- |
| 06:44:11, desktop | Purple case → reel → Brasswing Mantle ×1, kept | 13 results, 12 repeats, protected sale +150 | 594–868, 275 frames |
| 06:44:38, phone portrait emulator | Blue case → reel → Harbor Cap ×1, kept | 6 results, 5 repeats, preview equipped Frostband Visor ×3 | 992–1,238, 247 frames |
| 06:45:13, phone landscape emulator | Orange case → reel → Signal Lantern ×1, kept | 5 results, 4 repeats, protected sale +160 | 998–1,208, 211 frames |

Frame indices refer to raw capture, not edited playback. Across all 21 observed repeats, Studio markers retained the same prize and Open Again control. For each burst the largest connected white panel had exactly one bounding rectangle over the entire checked span. All **733 frames** contained non-white artwork in its central field and visible header/footer ink. These are decoded video frames, not a claim of 733 unique game renders. No regressions in the 73 wider visual samples: pastel navigation/controls and rarity fields, strong physical case colors, no extra tier labels on reward, wallet clear of core controls and device cutouts. Desktop had a fast section near 0.2 s between activations, comparable to the supplied reference. Mobile was emulated in Studio, not tested on physical hardware.

## Detached logic and layout checks

Tests reuse the prior Luau harness with the HUD and case functions from the candidate, GUI events and frame timing simulated. They are separate from the recordings above.

- 13 safe canvases × 3 preferences × 2 wallet locations = 78 combinations. 78 timed reveals, 234 one-shot skips, 78 motion switches, 78 cancellations, 312 reflows, 468 mock receipts. 7,749 marker samples with no edge crossings, maximum 0.5 px winner drift.
- 871 instant deliveries including 793 repeats without advancing the test clock; one 101-result burst. Same reward, accessory container and camera, title/amount controls and action identities on every repeat. No opening or reel/settle states on immediate delivery. Accessory part signatures match ordinary reveals. 78 quantity-adjusted protected sales and 78 equip previews. No premature or stale sale completion. 78 returns to normal. Mock wallet stayed at 10,000 and 36. The test also verified seven distinct normal label/rim colors and 58 timed instant changes.
- 27 fixed amounts across 2,106 layouts, including 999,999 → 1M, 999.99M, B, T, QD, QN, SX, SP and 1.79e308. Maximum 8 characters in tested examples. Combined top wallet within 0.5 logical px of safe-canvas center. R7 control reproduced a 37.5 px offset at the first tested 720p configuration.
- 1,872 additional simulated topbar geometries: 552 in-band placements, 1,320 fallbacks directly below the toolbar. In the actual Play samples the top pair appeared in the available bar on desktop and landscape, and just below it on narrow portrait.
- Sampled nominal text/fill contrast on non-click navigation, wallet and reward/confirmation controls: minimum 6.79:1. Not a rendered-font, icon, accessibility or universal background guarantee. Calls to play/mute were checked in simulation, not a measurement of recorded audio.

## Traceability

Place SHA-256: `26cc0c2d0558f0dc84d408a44914fc70fdc30bfd6b500b1df2b6e12e04f98bdb`.  
Client source SHA-256: `0337c4dc5aca9c607fc71be87162e1df97b2532e5db28efa02a6a567b088b5ef`.  
UI evidence only. No purchases, persistence or Inventory behavior tested or authorized.

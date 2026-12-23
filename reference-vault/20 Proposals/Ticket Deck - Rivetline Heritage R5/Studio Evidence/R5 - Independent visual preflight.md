# Rivetline R5 · Independent visual preflight
2026-12-16 · Interaction and art review, before the new Play capture. Not artistic approval. Reference: [[07 Rivetline R4 critique]], [[Industrial Cases - Review]] and Visual Contract v1.0, sections 1–3. The latest owner scope expands seven-tier visual prototypes, not production inventory or payments.

## The important difference is where the player looks

In **3.mp4 02:17.50 → 02:18.00**, the bird silhouette at the split pointer is the same object on the receipt. **8.mp4 09:09.00 → 09:09.50 → 09:21.00** similarly holds the hood, then marks the sale on the hood itself. The historical clips differ in reward styling. The shared behavior worth preserving is recognition, not identical panel geometry or exact timers. In the R4 Play recording at **00:30 → 00:32**, tiny colored bands sit under off-white tiles and the winner stays the size of its neighbors. The dark title above and small result bar below force the eye to hunt. Keep the hero at the pointer and bring the decision to it. One serif for the tier/title hierarchy, sans for prices, values and commands. Keep first; Quicksell secondary, unmistakable, physically distinct from its confirmation. A short readable acknowledgment belongs on the receipt, not over an unrelated menu.

### Measured color evidence

I sampled ribbon interiors on the Atlas PNGs **including the accessories**, in original frame pixels (left, top, right, bottom; exclusive bottom/right), not title bars or full-screen crops. HSV S is a descriptive signal rather than a target for every case. Compression, dark artwork and item mix matter.

| Frame | Crop | Median saturation | Pixels S > .45 |
|---|---|---:|---:|
| 02c · 3.mp4 02:17.50 | 100,74,540,150 | 70.2% | 88.9% |
| 02e · 8.mp4 09:09 | 100,99,540,175 | 60.4% | 88.6% |
| 02h · R4 00:30 | 428,407,1492,543 | 4.3% | 18.9% |
| 03g · R4 00:32 | 678,407,1242,543 | 4.7% | 16.8% |

Use saturated edge-to-edge fields, not a wash or hairline; avoid turning black/gold into brown or confusing a tier with the accessory's own rarity. The latter must be named as well as colored. Use dark separation behind gold and keep the split index legible over blue/yellow. Preserve a consistent model scale through the hero growth, no tile swap or last-frame jump.

### R5 candidate ink audit

Calculated, **not measured on a live screen**. sRGB luminance contrast, 8-bit rounded blends, opaque #FCF8EF, 4%, 8.5%, 11% mix toward ink for hover / selected / selected hover. Header minimum on #0E2231 at 5% transparency over white.

| Case | Ink | Normal | Hover | Selected | Selected + hover | Price worst | Heading min |
|---|---|---:|---:|---:|---:|---:|---:|
| Common | #0B54BA | 6.62 | 6.21 | 5.81 | 5.58 | 5.94 | 7.18 |
| Uncommon | #006D39 | 6.10 | 5.74 | 5.38 | 5.19 | 5.99 | 9.12 |
| Rare | #BE1C36 | 5.81 | 5.45 | 5.05 | 4.86 | 5.89 | 6.50 |
| Epic | #875700 | 5.84 | 5.54 | 5.18 | 4.99 | 6.03 | 10.92 |
| Legendary | #1D1620 | 16.68 | 15.42 | 14.07 | 13.31 | 5.62 | 8.79 |
| Mythical | #7720B2 | 7.52 | 7.03 | 6.55 | 6.24 | 5.84 | 6.79 |
| Ultimate | #B23707 | 5.76 | 5.41 | 5.08 | 4.88 | 5.97 | 7.54 |

The colored text can remain expressive at ordinary sizes without yellow-on-white. Technical minimums do not test the thin Antique strokes, actual TextScaled reduction, or contrast lost to capture resampling. Inspect the longest label at its smallest scale. Keep a selection stripe, textual rarity and one clear neighboring price.

## Model and interaction checks

I compared all seven R4 Play selections at **00:02, 00:07, 00:12, 00:17.5, 00:23, 00:28.5, 00:34** and the open purple lid at **00:29.5**. Preserve these authored cases: cobalt timber, arched green trunk, red low twin-catch courier, yellow upright, black barrel lid, violet ribbed cam, stepped orange vault. The purple crate’s two fine brass rails and quarter-turn square against broad uninterrupted violet ribs make the mechanism legible. A second crest or stronger bloom would disguise that. New model churn is lower-value than these specific fixes:

- **Priority 1 · cold switching.** R4 00:06.50 and 00:17.00 flash an unrelated fallback. Use the matching authored icon as a temporary poster. Immediately open while loading and switch A→B→A to test the actual mechanism, not just the resting thumbnail.
- **Priority 1 · fitting.** Independent camera projection of the R5 accessory prototype predicted the right tip of Brasswing outside a square viewport by 2.9% at half-height 2.07. At 2.32 it fits with about 3.1% to spare. Check the gunmetal/brass tips in Odds, ribbon and large reward. Other six principal silhouettes fit in the probe projection. This is a geometric estimate, not a rendering pass.
- **Priority 1 · deliberate sale.** R4 00:39 placed Confirm at the first tap site. Try a second tap immediately, then Cancel, then deliberately sell once. The receipt, selected artwork and mock RAP must survive cancellation, rotation and repeat input. A simulated payout of 100% mock RAP, no fee, must never become a real balance change or grant. No accidental Keep from tapping the old Cancel location.
- **Priority 1 · short screens.** R4 portrait at 00:48 and landscape at 00:51 clipped final visible row labels. Test 389×704 and 749×331 **safe** sizes, first/last selection, odds, rotated selected tier, hero, max price and native player list. Do not compress the touch areas under 48 rendered px. Check movement and jump remain reachable; a simulator capture is not a physical-device test.
- **Priority 2 · pacing.** Keep R4 natural durations 2.64 / 2.76 / 2.75 / 2.91 / 3.04 / 3.03 / 3.23 s and 0.20 s reduced. R4 Atlas timings Common 02.567 → 03.183 → 05.183; Mythical 28.967 → 29.717 → 31.967; Ultimate 34.450 → 35.383 → 37.683. Keep the recognition interval within that budget; no added hold. Check that the final approach keeps moving, the winning item stays centered, neighbors dim and the first clear result is in sync with one seat cue. Distinguish material, mass and restrained local light rather than louder full-screen effects. Skip and reduced-motion must preserve the same winner and not replay delayed sounds.

**Review scope:** independent native-art critique using local historical/R4 stills, R4 scripts, visual contract, and R5 proposals. The actual R5 Studio footage, device interactions and audible mix remain separate verification. No asset, game, balance, or build was modified by this reviewer.

## Integrated source cross-check (pre-Play)

- Candidate register inks match the table. **Price worst** above is the stress calculation for the neutral price (#465765); the selected price actually uses the same hue as the name, so use **4.86:1** as the joint minimum. The desktop 100% target spans 580 × 398 when height allows, down from R4's 725-wide cap. The new 48 px touch row floor, delayed snap and exact whole-row viewport directly address the R4 footer.
- All seven reel entry, lock and reward timings compare equal to R4. Solving the R5 and R4 curves for the final 0.1 of a slot (13-slot sweep) gives **0.445–0.599 s** from that point to receipt in R5 vs **0.614–0.783 s** in R4, including the existing settle time. The R5 center art now grows during the last 0.29–0.43 s; it is not required to sit idle.
- Lens fit correction in candidate: Brasswing **2.36**. The principal-solid projection now occupies **86.1%** of a square viewport's width and leaves **3.9%** at its nearest edge. All seven use square reel art mounts. Check the crown on yellow, lantern on orange and wing tips on purple at normal playback.
- Prioritize the fast switch → Odds → Open sequence and a very short phone rotated landscape. A selected case label alone is insufficient evidence of loaded geometry, and the Roblox player list is independent of movement controls.

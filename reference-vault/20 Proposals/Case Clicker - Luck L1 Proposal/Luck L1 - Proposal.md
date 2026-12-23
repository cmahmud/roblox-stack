---
tags: [case-clicker, economy, luck, proposal]
status: owner approved A + P1, hidden odds, cases as sink (2026-12-19); prototype in progress
date: 2026-12-19
---

# Case Clicker: Luck L1 proposal

**Research only. Nothing is built.** This note compares three ways the existing "Case Luck" upgrade row (shown as *Unavailable* in the main build) could work. It is based on a detached simulation of the current rules with the Q3 boosted-click rule from [[Economy Q3 Prototype - Review]]. Prices, odds, item values, the 10K start, the 1B rebirth and 8→3 s openings are unchanged. Owner approval is needed before any build.

## The constraint: return to player (RTP)
Each case currently returns **88.6–92.1 %** of its price in average item value. Any luck that moves odds toward higher rarities raises RTP. Above 100 %, every opening is expected profit and the click economy stops mattering. This proposal therefore caps every formula so that **every case stays at or below 96 % RTP**. That cap is a proposal value, not an approved one.

## Options simulated
Assumptions for all options: luck is a normal Case-Bux upgrade that **resets at Rebirth** (like Click Power and Speed); the price is the U1 placeholder 1,250 + 1,250 × level; and players buy a level once cash ≥ 5 × its price.

| Option | How it works | Max level within 96 % (K_max) | First level where any case > 100 % |
| --- | --- | ---: | ---: |
| **A. Rarity tilt** (1 % per level) | Each rarity step up within a case becomes (1 + 0.01·k)× more likely relative to the case's lowest rarity, renormalised | **12** | 27 |
| A (2 % / 3 % per level) | Same, steeper | 6 / 4 | 14 / 9 |
| **B. Top boost** (5 % per level) | The case's best rarity × (1 + 0.05·k), taken from its worst rarity | **1** | 4 |
| B (10 % per level) | Same, steeper | 0 | 2 |
| **C. Discovery luck** (10 % or 25 % per level) | Rarity odds unchanged; within the rolled rarity, items not yet found this run are (1 + d·k)× more likely | 50 (tested limit) | none in expectation (see caveat) |

A at 1 %/level reaches the same final odds as A at 2 %/level, with twice the levels. Case 1 (Common) hits the cap first, at 95.7 %.

**What the odds look like at A's cap (k = 12):**
- Common case: 90 / 9 / 1 → **88.8 / 9.9 / 1.2 %**
- Mythical case: 25 / 70 / 5 → **22.8 / 71.5 / 5.7 %**
- Ultimate case: 10 / 27 / 63 → **8.4 / 25.4 / 66.3 %**

RTP per case at the cap is 90.3–95.7 %.

## Effect on time to first Rebirth
Medians over 96 seeds per profile (fresh seeds 905000–905047 and 906000–906047). The Q3 rule is on and the case choice is W4's normal setting. None of the variants failed the 40-run shortcut audit.

| Variant | Desk sell | Desk collect | Touch sell | Touch collect | Final level | Case-Bux spent on luck |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| No luck (Q3) | 7.155 h | 7.311 h | 10.590 h | 10.829 h | – | – |
| A 1 % | +0.51 % | +0.59 % | +0.67 % | +0.44 % | 12 | 97,500 |
| A 2 % | +0.26 % | +0.18 % | +0.39 % | +0.26 % | 6 | 26,250 |
| B 5 % | +0.06 % | +0.01 % | +0.07 % | +0.01 % | 1 | 1,250 |
| C 10 % | +0.91 % | +0.92 % | +0.98 % | +0.76 % | 50 | 1,593,750 |
| C 25 % | +0.85 % | +0.94 % | +0.95 % | +0.77 % | 50 | 1,593,750 |

Q3 qualification time barely moves (≈652 s, 0 to +0.15 %).

**Main finding:** within a safe RTP cap, luck **does not make the first Rebirth faster**. It is slightly slower, because the Case-Bux spent on luck (which resets) is worth more than the small extra return. Luck cannot be the economy's speed lever without breaking RTP. Its real value is feel and collection: rarer pulls and new items. It should be priced and presented as that, not as a money upgrade.

## Caveat for option C
C keeps the **average** RTP unchanged for a random half-discovered collection. But at d = 25 %, k = 50 (undiscovered items 13.5× as likely), specific discovery states range from **79 % to 102 %** RTP. For example, a player who has found only the cheap items in a rarity gets steered toward the expensive ones. A C build would need a lower multiplier cap, or value-neutral weighting within a rarity. Either would need its own bound check before approval.

## Recommendation (for the owner to decide)
1. **Preferred: A. Rarity tilt, 1 % per level, max 12 levels, resets at Rebirth.**
   - It is the "real luck" players expect. Rarer pulls are visibly more likely, every case stays at or below 96 % RTP, and odds can be shown exactly per level in the existing Odds panel.
   - It has a negligible effect on pacing (+0.4 to 0.7 %).
   - The upgrade price still needs its own simulation, since 1,250 + 1,250·k is a placeholder.
2. **Alternative: C. Discovery luck**, only if collection is the goal. It needs a lower cap and a bound check first.
3. **Not recommended: B. Top boost.** It hits the cap after 1 level, so it is too steep to be a meaningful upgrade.

## Owner decisions (2026-12-19)
- **Formula:** chose **A. Rarity tilt, 1 % per level, max 12 levels, resets at Rebirth**. The price curve is being simulated (`Evidence/Pricing/`).
- **Hidden case contents and odds (new direction):** the owner does not want players to see which items are in which case, or any item's or rarity's chance. Players should learn it by playing. This reverses the "show exact odds per luck level" gate below **unless** cases ever become paid random items. Roblox rules (best practices 2026-12-15): crates and luck boosts bought with Robux, *or with currency bought with Robux*, need a PolicyService check and every outcome's % odds shown before purchase. So hidden odds are only compatible with **no Robux path into Case-Bux, cases or luck** (no Case-Bux packs, no Double Case-Bux pass, no paid luck boosts). The owner must confirm which way to go. This ties to open question C02.

## Owner approval (2026-12-19)
> "approve P1, keep odds hidden and cases as a sink"

- **Luck:** A rarity tilt, 1 %/level, max 12, resets at Rebirth. Price for level k→k+1 is 1,250 + 1,250k (12 levels = 97,500 Case-Bux).
- **Hidden odds:** players see no case contents preview and no item or rarity chances; they learn by opening. **Consequence (Roblox paid random items rules):** no Robux path into Case-Bux, cases or luck. That means no Case-Bux packs, no **Double Case-Bux** pass and no paid luck boosts. The Unobtainables pass needs a separate policy check before design. Skip Animation, VIP and Custom Profile Cosmetics are unaffected. If any of those is wanted later, the odds decision must be revisited first (C02).
- **Economy model:** cases are a Case-Bux sink (RTP below 100 %, currently 88.6–92.1 %, ≤ 96 % with luck). Clicking is the main income; items supply collection, variance and occasional big wins.
- Prices, item values and case odds themselves remain provisional (DEC-014).

## Owner changes (2026-12-19, later)
- **Luck to 100 %, rescaled:** luck shows 1 % to 100 % like the original game. The full 100 % equals the approved safe maximum (the previous level 12: best case 95.7 % RTP), so each 1 % adds a tilt of 0.0012 per rarity step: w·(1 + 0.0012·k)^(i−lo). Case prices are unchanged. The 100-level price curve needs a new simulation. The 12-level P1 approval is superseded for the level count.
- **Item values from real RAP ratios (simulate first):** in-game value should be proportional to the Roblox RAP snapshot, replacing the compressed per-rarity bands (e.g. Dominus Praefectus RAP 572,772 → 4,834 today; Dominus Frigidus RAP 28M → 5,350). Case prices and odds must be re-simulated to keep cases a sink. Nothing changes in a build until the owner approves the results. Note that the existing Main Session and L9 contracts keep archived Roblox RAP separate from Case-Bux values; building this needs an explicit owner override of those contracts.

## Owner change L3 (2026-12-19): very expensive luck
> "luck should be VERY expensive to upgrade" · "luck should not stay with rebirth. no upgrade besides multi case opening should stay. and luck should cost about 2b"

- **Price:** all 100 levels together cost about **2B Case-Bux**, replacing the 6 % curve (2.8M). Four geometric curves are being simulated (`Evidence/L2 Luck100 and RAP values/L3 Expensive luck/`).
- **Reset:** luck **still resets at Rebirth**. Only Multi-Open survives Rebirth.
- **Trade-off:** because a first run earns about 1B, players cannot reach 100 % within one run without delaying Rebirth. That trade-off is intended.

### L3 results (Codex `codex`, Astra low)
Evidence: `Evidence/L2 Luck100 and RAP values/L3 Expensive luck/`. 32,256 trials; archived matches and adjusted baseline replays pass; the failing control fails; no shortcut failures (some shortcut profiles hit the 48 h limit).

| Curve (2.0B total) | Cautious buyer: first Rebirth | Level at Rebirth | Eager | Max-luck-first: L100 / Rebirth |
| --- | ---: | ---: | ---: | ---: |
| Luck off (Mythical 825) | 7.279 h | – | – | – |
| **E1 500 × 1.1416^k** | **9.558 h (+31.3 %)** | 98 | +37.9 % | 9.25 / 9.94 h |
| E2 1,000 × 1.1331^k | +31.7 % | 98 | +38.1 % | 9.27 / 9.96 h |
| E3 5,000 × 1.1132^k | +35.1 % | 99 | +37.0 % | 9.18 / 9.91 h |
| E4 25,000 × 1.0933^k | +37.6 % | 100 | +35.5 % | 9.06 / 9.81 h |

- E1 cautious reaches level 10 at 17 min, 25 at 1.9 h and 50 at 3.0 h.
- **The simulated buyer is greedy:** it buys whenever cash ≥ 5× price, so it ends near level 100, about 2.3 h (≈ +31 %) later than without luck.
- **Luck does not pay back.** Items are under 1 % of Rebirth wealth and cases are a sink, so every Case-Bux spent on luck delays Rebirth with no return. A player who optimises will skip luck. Luck at 2B is a pure prestige/feel purchase that costs about 2–3 extra hours per run if maxed.
- Max RTP is 95.8991 %, so the sink holds.

## Owner approval L2 (2026-12-19)
> "approve 0.01 values and prices, accept the 6% luck curve"

- **Item values:** in-game value = round(0.01 × Roblox RAP snapshot) (per `rap_values_by_item.csv`, s = 0.01). This is an explicit owner override, for the prototype line, of the earlier Main Session / L9 rule that kept archived Roblox RAP separate from Case-Bux values. The RAP snapshot is dated 2026-12-19 and is not refreshed live.
- **Case prices:** Common 8, Uncommon 17, Rare 34, Epic 61, Legendary 125, Mythical 825, Ultimate 6,489. Case odds are unchanged.
- **Luck:** 0–100 %, tilt 0.0012 per level; price for level k→k+1 = round(500 × 1.06^k), 2,819,181 total; resets at Rebirth. Max-luck RTP is ≤ 96 % for every case (Mythical 95.9 %).
- **Unchanged:** hidden odds, cases as a sink, and no Robux path into Case-Bux, cases or luck.

## L2 simulation: luck to 100 % and RAP-ratio values (2026-12-19)
Evidence: `Evidence/L2 Luck100 and RAP values/` (Codex `codex`, Astra low). Reproduction: W4 240/240, Q3 384/384, Pricing medians matched; 34,560 trials; 0 shortcut failures; the failing control fails.

**Luck 0–100 % (tilt 0.0012/level; 100 % equals the old level 12 exactly, peak RTP 95.704 % with current values):**

| Curve (k→k+1) | Total 100 levels | Cautious: first Rebirth | 100 % reached | Eager |
| --- | ---: | ---: | ---: | ---: |
| Q1 125 + 125k | 631,250 | +4.24 % | 3.0 h | +8.78 % |
| Q2 250 + 250k | 1,262,500 | +3.09 % | 3.9 h | +8.91 % |
| Q3 250 × 1.05^k | – | +2.77 % | 3.9 h | +5.83 % |
| **Q4 500 × 1.06^k** | **2,819,181** | **+2.60 %** | **4.2 h** | +6.18 % |

No 100-level curve meets ±1 %. Cheap early levels cost the most time, because Case-Bux spent early compounds. Q4 (cheap start, expensive late) is closest.

**Item value = s × Roblox RAP (case odds unchanged; prices set for ≈ 90 % return):**

| s | Derived prices, Common → Ultimate | Peak RTP at luck 100 % |
| --- | --- | ---: |
| 0.001 | 2, 2, 4, 7, 13, 81, 649 | 97.67 % |
| 0.01 | 8, 17, 34, 61, 125, 804, 6,489 | 98.40 % |
| 0.05 | 37, 85, 170, 303, 624, 4,018, 32,443 | 98.45 % |

- **Clicks still dominate in every case:** items are 0.02–0.9 % of first-Rebirth wealth. Median first Rebirth: 7.16 / 7.29 / 7.49 h (luck off).
- **Mythical is the problem case:** its 5 % rarity-7 chance includes the Dominuses (Frigidus RAP 28M). At s = 0.01 only 4.4 % of Mythical openings return their price, and 0.97 % return 10×. Luck pushes it to 98.4 %.
- **s = 0.001** rounds starter prices to 2, giving the Common case only a 54 % return.
- **s = 0.01 and 0.05:** some desk/touch profiles more than double their first-Rebirth spread. Pooled spread does not double.

**Planner recommendation (pending owner approval):** s = 0.01, with the Mythical price raised from 804 to **825** so max luck stays ≤ 96 % (base return 87.7 %, max 95.9 %). This keeps a single luck formula for all cases. Prices: 8 / 17 / 34 / 61 / 125 / 825 / 6,489. Common returns 82.8 % because of whole-number rounding. Luck-100 price: Q4 (+2.6 %), or one more round of back-loaded curves if ±1 % is required. Building RAP values needs an explicit owner override of the Main Session and L9 "archived RAP stays separate from Case-Bux" rules.

## Price curve simulation (option A, 1 %/level, max 12)
Evidence: `Evidence/Pricing/`. Reproduction: W4 240/240, Q3 384/384; 41,472 trials; all no-buy controls match no-luck; every combination passes the 40-run shortcut audit; the failing control fails. Results are pooled across the four profiles, 96 seeds each.

| Curve (price for level k→k+1) | Total for 12 levels | Cautious buyer (cash ≥ 5× price): first Rebirth | Levels 4 / 8 / 12 reached at | Eager buyer (≥ 2×) |
| --- | ---: | ---: | --- | ---: |
| No luck | – | 7.331 h | – | – |
| **P1 linear 1,250 + 1,250k** | **97,500** | **+0.74 %** | **1.13 / 2.01 / 2.80 h** | +1.15 % (12 by 1.42 h) |
| P2 1,000 × 1.6^k | 467,459 | +0.45 % | 0.87 / 3.48 / 3.84 h | +0.99 % |
| P3 2,500 × 1.8^k | 3,611,973 | +0.36 % | 2.64 / 3.80 / 4.33 h | +0.68 % |
| P4 5,000 × 2.2^k | 53,558,345 | +1.50 % | 3.70 / 4.19 / 6.30 h | +1.78 % |
| Free (all 12 at start) | 0 | +0.04 % | – | – |

- **Luck itself has almost no effect on speed.** Free luck changes time to first Rebirth by only +0.04 %. All of the slowdown is the Case-Bux spent on it, which resets at Rebirth. That confirms luck is a feel and collection upgrade.
- **Recommendation: P1 linear.** Cautious buyers reach level 12 in 2.0–3.5 h (by profile) and stay within ±1 % (p10 and p90 included). It is the cheapest curve and spreads the levels across the first few hours. P2/P3 are viable if touch players finishing later is acceptable. P4 breaks the ±1 % budget.
- **Context, median cash with luck off:** desk ≈ 7K at 15 min, 31K at 1 h, 74K at 2 h; touch ≈ 4–6K at 15 min, 13–16K at 1 h, 36K at 2 h. Desk reaches tens of millions by 4 h, once the Q3 boost is running.
- **Caveats:** the simulation keeps W4's synthetic 10K start and a simple threshold buyer, and models one run only.

## Gates before any build
- **Owner choices:** formula, per-level step, max level, whether luck resets at Rebirth or becomes a Tix upgrade, and the RTP cap (96 % proposed).
- **Odds disclosure:** the Odds panel must show the exact odds at the current luck level. If luck or Case-Bux ever becomes purchasable with Robux, Roblox's paid random items rules apply, and boosts must show numerically how odds change when they start, stack or expire ([[Shop S1 - Roblox policy and release gates]]). Open question C02 is still unresolved.
- **Pricing:** simulate the luck price curve separately (DEC-014: prices come from simulation).
- **Build:** a prototype would go in a disposable copy, with a headless odds test, a failing control and Studio verification.

## Evidence
`Evidence/`: `README.md` (commands, timings), `rtp_by_level.csv` (exact per-case odds and RTP at every level), `summary.csv`, `trials.jsonl` (18,432 trials), `shortcut_audit.csv`, `reproduction_check.json`, `control.log`, `SHA256SUMS.txt`.
- **Reproduction:** W4 240/240; no-luck Q3 identical to the archive on 192/192 fresh trials.
- **Failing control:** fails as intended.
- **Simulation worker:** Codex `codex_2`, Astra low. A first attempt on free DeepSeek stopped at its usage limit before producing results.
- **Model limits:** one run only (no second Rebirth cycle). The buying policy is a simple threshold.

### L4 character style thresholds (Codex `codex`, Astra low)
Evidence: `Evidence/L2 Luck100 and RAP values/L4 Style thresholds/` (`thresholds.csv`, `jumps.csv`). Each old threshold was mapped to the new-economy owned inventory value at the old threshold's median collector crossing time. All 384 baseline replays matched; no extrapolation was needed.

| Style | Proposed minimum owned value |
| --- | --- |
| Classic | 0 |
| Wool | 230, 240, 250, 260, 270 |
| Stone | 280, 290, 300, 310, 320, 370, 880, 3,000 |
| Neon | 4,600, 7,400, 11,000, 14,000, 21,000, 37,000, 82,000, 340,000 |

- **Not ready to build.** The inherited sim starts with 10,000 Case-Bux, so the first ten nonzero bands all fall at about 9.8 s and are spaced only to keep them in order. Main Session Progression starts at zero, so the early bands need a zero-start rerun.
- Every run reached all bands before Rebirth; 52.1 % reached the top band by 3 h.
- 274 of 306,165 openings (0.09 %) jumped ≥ 3 bands; the largest jump skipped 19 bands. Only 2 of 920 drops worth ≥ 143K advanced ≥ 3 bands.

## Owner approval L3 (2026-12-19)
- Approved **E1**: luck level k costs round(500 × 1.1416^k), levels 0–100 (total 1,992,058,058), tilt 0.0012 per level, resets at Rebirth. Only Multi-Open survives Rebirth.
- Thresholds: re-run the L4 study from a zero Case-Bux start before building (L4b).

### L4b thresholds from a zero start (Astra low, `codex_2`)
Evidence: `Evidence/L2 Luck100 and RAP values/L4b Style thresholds zero start/`. Both economies start at 0 Case-Bux. The new economy uses E1 luck with the cautious buyer (luck off reported separately). All 22 old median first-hit times are distinct, so no filler spacing was needed. The 10k-start replay reproduces L4 byte-for-byte, and a wrong Mythical price (826) fails it.

**Proposed (time-match):** 0, 35, 110, 160, 260, 340, 510, 680, 860, 1,100, 1,300, 1,400, 1,900, 2,400, 4,400, 6,500, 9,300, 11,000, 18,000, 30,000, 72,000, 350,000.

- Top band 350,000: 0 / 96 / 192 of 192 runs at 1 h / 3 h / Rebirth, the same as the old 250,000 band. The "rarer" adjusted alternative (7,400,000) was not recommended: no run reaches it within 3 h, and without luck only 50 of 192 reach it by Rebirth.
- Single keeps jumping ≥ 3 bands: old 5 events (max 3); E1 90 events in 71 of 192 runs (max 8); luck off 109 (max 8). The first keep never jumps 3 bands. This comes from real RAP ratios: rare items are worth much more relative to common ones.

## Owner approval L4b (2026-12-19)
- Approved the 22 time-matched thresholds (top band 350,000). Build rev 9 with E1 luck and these thresholds.

## Finding: the RAP snapshot is stale (2026-12-19)
- The owner compared Viridian Domino Crown with a current third-party value page: RAP 171,966. Our value uses RAP 133,667, which gives 1,337 Case-Bux instead of about 1,720.
- **Cause:** our source, the official `economy.roblox.com/v1/assets/{id}/resale-data`, still returns 133,667, but its newest price point is dated 2025-01-28.
- **Spot checks:**
  - Tixvalk's newest point is 2024-12-20.
  - Item 1365767's newest point is 2025-01-31.
  - Gold Spartan and Dominus Empyreus have no points.
- The endpoint's `recentAveragePrice` appears frozen since about January 2025. `observedUtc` 2026-12-19 is only when we fetched it, not when the RAP was in effect. This breaks the L1 rule to keep verified-at separate from effective time.
- **Impact:** all prototype item values and case prices are calibrated to RAP as of early 2025. Relative ratios may have drifted. If values are refreshed, case prices must be recalibrated to keep RTP ≤ 96 %.
- A current RAP source needs owner approval. Third-party value sites are not currently an approved source under the L1 and Task A rules.

## Owner approval L5 (2026-12-19): Rolimons RAP
- Approved Rolimons as the RAP source for the prototype. Rule: one read of the public item-details API (`api.rolimons.com/items/v1/itemdetails`), using the `rap` field only, never Rolimons "value". Record fetch time and SHA.
- Fetched 2026-12-19T22:55:23Z: 2,514 items, covering all 1,949 prototype items with RAP > 0.
- Drift versus the stale official RAP:
  - median ×1.37; p10 ×0.83; p90 ×2.64; range ×0.04–×131.
  - Some items with no recent sales are unchanged (Dominus Empyreus, Gold Spartan).
- Next: the L5 sim recalibrates the 7 case prices (≤ 96 % at max luck) and the 22 style thresholds. Rev 10 then builds them in.

### L5 results (Astra low, `codex_2`)
Evidence: `Evidence/L5 Rolimons RAP refresh/`. The archived L2/L3 replay passes, and a wrong-price control fails.

| Case | Old → new price | Base RTP | Max-luck RTP |
| --- | ---: | ---: | ---: |
| Common | 8 → 12 | 83.42 % | 85.69 % |
| Uncommon | 17 → 26 | 87.55 % | 89.75 % |
| Rare | 34 → 52 | 88.77 % | 90.36 % |
| Epic | 61 → 97 | 89.74 % | 91.52 % |
| Legendary | 125 → 227 | 89.72 % | 92.59 % |
| Mythical | 825 → 1,316 (raised from 1,302 for the 96 % cap) | 89.04 % | 95.94 % |
| Ultimate | 6,489 → 8,420 | 89.99 % | 94.32 % |

- **First Rebirth, zero start:** E1 cautious buyer 9.643 h (level 98); luck off 7.372 h. With the old values from a zero start: 9.594 / 7.326 h.
- **Thresholds:** 0, 28, 84, 130, 210, 350, 550, 790, 990, 1,200, 1,600, 1,900, 2,500, 3,300, 5,300, 7,200, 12,000, 15,000, 27,000, 44,000, 86,000, 300,000.
- **Band jumps:** single keeps jumping ≥ 3 bands: E1 129 events in 102 of 192 runs.
- **Projected-RAP issue:** 94 prototype items carry the Rolimons `projected` flag, meaning RAP likely inflated by manipulated sales.
  - Example: Beach House Fedora RAP 2,310,295 vs Rolimons value 25,000; ×131 vs the old RAP.
  - These distort case EV and therefore prices. Needs an owner decision before rev 10.

## Owner decision L5b (2026-12-19): projected items
- The owner chose to value Rolimons-projected items by Rolimons value instead of RAP.
- Only 4 of the 94 projected items have a Rolimons value. For the other 90 (planner default, flagged to the owner), use min(current Rolimons RAP, January 2025 official RAP).
- Re-run of prices and thresholds: `Evidence/L5 Rolimons RAP refresh/L5b Projected items/`.

### L5b results (Astra low, `codex`)
Evidence: `Evidence/L5 Rolimons RAP refresh/L5b Projected items/`. L5 is reproduced byte-for-byte and a wrong-price control fails. Value sources: 1,855 items use Rolimons RAP, 4 use Rolimons value, and 90 use the projected minimum RAP.

- **Case prices:** 11 / 24 / 47 / 88 / 202 / 1,229 / 8,379.
  - Base RTP is 86.25–90.00 %.
  - Max-luck RTP is 88.50–95.96 %. Mythical was raised from 1,211 to 1,229 to meet the 96 % cap.
- **First Rebirth, zero start:** E1 cautious buyer 9.639 h; luck off 7.361 h.
- **Thresholds:** 0, 27, 80, 120, 200, 340, 490, 750, 930, 1,100, 1,500, 1,800, 2,400, 3,100, 4,900, 6,500, 11,000, 16,000, 25,000, 44,000, 86,000, 340,000.
  - The top band is reached by 50 % of runs at 3 h and 100 % by Rebirth.
- **Band jumps:** E1 has 100 events of ≥ 3 bands across 84 of 192 runs; the largest jump is 6 bands.
- **Example item:** Beach House Fedora is now worth 250 Case-Bux.

## Reference: historical Case Clicker case prices (owner request, 2026-12-19)
Read from the owner screenshot collection (`30 References/Historical Case Clicker - Local Video Atlas/Owner Screenshot Collection/`). The recordings are ordered 1 → 9; exact dates are unknown. Prices changed between versions.

| Recording | Cases and prices (Case-Bux) | Click rate |
| --- | --- | --- |
| 1 · 02:05 (earliest, 6 cases) | Common 2,500 · Uncommon 5,000 · Rare 7,500 · Epic 10,000 (blurry) · Legendary 25,000 · Omega **100 R$** | 340 per click |
| 6 · 00:10 (10 cases) | Common 2,500 · Uncommon 5,000 · Rare 17,500 · Epic 50,000 · Legendary 125,000 · Mystic 250,000 · Amethyst 500,000 · God 1,000,000 · Omega (not visible) | 25 per click |
| 7 · 04:39 | Common 2,000 (odds shown: Common 80 %, Uncommon 20 %) | – |
| 8 · 02:30 | God 10,000,000 (odds shown: God 45 %, Amethyst 40 %, Mystic 9 %, …) | – |
| 8 · 09:00 | God 20,000,000 (19 × = 380.0M) | – |

- **The original used its own item values, not RAP.** Raw Bacon Hair ×21 = 336.8M (about 16M each); Dominus Empirium ×21 = 929.2M (about 44M each). Late-game wallets reached 1.6T.
- **The original showed odds ("Chances") and sold a Robux case** (Omega, 100 R$). The prototype hides odds by owner decision, which is only allowed because there is no Robux path into cases (see hidden odds).
- **Scale compared with the prototype (L5b):**
  - The cheapest case cost 2,000–2,500, about 80–100 clicks at 25 per click. The prototype's Common costs 11, about 1 click at 10 per click.
  - Top-to-bottom price ratio: 10× (recording 1), 400× (recording 6), 5,000–10,000× (recording 8). The prototype is 762×.

## Owner decision L6 (2026-12-19): original case prices
- Use the original game's case prices exactly: Common 2,500 · Uncommon 5,000 · Rare 17,500 · Epic 50,000 · Legendary 125,000 · Mythical 250,000 · top case 1,000,000 (the original God price).
- Rename Ultimate to **Divine** (not "God").
- Item values are curved from the L5b source prices to fit these fixed case prices, keeping RTP < 100 % and ≤ 96 % at max luck. Sim L6 runs next, then rev 10.

### L6 results (Astra low, `codex`)
Evidence: `Evidence/L5 Rolimons RAP refresh/L6 Original prices/`. The L5b replay matches byte-for-byte, and a wrong-price control fails.
- **No single item-value curve fits the original prices evenly.**
  - The best piecewise curve gives base RTP of Common 77.7 %, Uncommon 93.1 %, Rare 76.9 %, Epic 77.8 %, Legendary 74.7 %, Mythical 92.7 % and Divine 70.9 %.
  - Max-luck RTP stays ≤ 96 % for every case.
  - Cause: the original price ratios do not match the expected value of our 7 case pools.
- **Click income:** ×1.96 keeps the first Rebirth at 7.32 h with luck off, or 9.07 h for the E1 buyer, who reaches luck 98.
- **Thresholds:** the early bands collided and were resolved using later distinct medians: 0, 240, 640, 1,100, 2,800, 8,200, 14,000, 20,000, 28,000, 39,000, 48,000, 56,000, 70,000, 90,000, 120,000, 150,000, 200,000, 230,000, 330,000, 440,000, 540,000, 940,000.
- **Open:** even RTP needs either per-tier value scaling or a change to case odds/pools. Owner decision needed.
- **Owner decision L6b (2026-12-19):** scale values per rarity tier, so each case returns about 90 % at base and ≤ 96 % at max luck. Odds stay unchanged and hidden.

### L6b results (Astra low, `codex_2`)
Evidence: `Evidence/L5 Rolimons RAP refresh/L6b Per-tier values/`. The L6 replay matches byte-for-byte, and a wrong-price control fails.

- **Tier multipliers × source price:** 2.440 · 1.859 · 3.858 · 5.834 · 7.147 · 2.729 · 1.141 (tiers 1–7).
- **RTP:** every case's base RTP is 90.00 %; max-luck RTP is 91.7–93.8 %.
- **Ranking inversions:** 91,122 item pairs across tiers now rank differently from their RAP.
- **Example values:**

  | Item | Value |
  | --- | ---: |
  | Viridian Domino Crown | 196,296 |
  | Tixvalk | 1,718,190 |
  | Dominus Empyreus | 15,498,181 |
  | Beach House Fedora | 68,224 |

- **Click income:** multiplier ×1.93, base click 19. First Rebirth takes 7.35 h with luck off; the E1 buyer takes 9.04 h and reaches luck 98.
- **Style thresholds:** 0, 180, 550, 2,400, 3,400, 9,800, 16,000, 23,000, 33,000, 44,000, 55,000, 63,000, 80,000, 100,000, 130,000, 170,000, 220,000, 260,000, 360,000, 460,000, 610,000, 1,100,000.
  - 3 early bands used the collision rule.
  - The top band is reached by 50 % of runs at 3 h.
  - Jumps of ≥ 3 bands: 61 per 283K keeps; the largest jump is 5 bands.
- **Owner approval (2026-12-19):** build rev 10 with the L6b prices, values, click multiplier ×1.93, thresholds and the Divine name.

## Owner direction L7 (2026-12-19): cases are the core loop
- The owner said: "the primary thing in this game is opening cases, not clicking" and asked whether players should profit, even minimally.
- This reverses the earlier "cases are a sink" decision, pending simulation. Next, sim L7 tests profitable case RTP (base and luck-scaled). The 8 s spin and Multi-Open are the throttle. Original prices and the ~2B luck curve are kept.

### L7 results (Astra low, `codex`)
Evidence: `Evidence/L5 Rolimons RAP refresh/L7 Profitable cases/`. S0 replays L6b; a wrong-price control fails.

- **Case-first player (clicks only when broke):**
  - At base RTP 90–103 % (S0–S3), no run reaches Rebirth within 48 h.
  - **Why:** an 8 s spin limits profit per hour to (RTP − 1) × price ÷ 8 s. Reaching 1B in about 7 h needs roughly +35 % per Divine opening.
- **S4:** f = 1.533 (base 138 %, max luck 156–195 %), t = 0.013, m = 1.93.
  - First Rebirth: p10 5.29 h, median 7.12 h, p90 9.22 h.
  - 99.999 % of income comes from cases.
  - Luck buyers reach Rebirth in 4.56 h, at luck level 90; luck breaks even at level 34.
  - 79 % of runs needed a cash recovery.
  - Caveats: Divine farming dominates, and Multi-Open after Rebirth may inflate profits.
- **S4 thresholds:** 0, 280, 840, 3,600, 5,200, 15,000, 25,000, 36,000, 50,000, 67,000, 84,000, 97,000, 130,000, 160,000, 210,000, 260,000, 360,000, 420,000, 570,000, 800,000, 1,000,000, 1,800,000.
- **Owner decision L7 (2026-12-19):** chose S4 (base 138 %, t = 0.013, m = 1.93; cases are the main income). Build rev 11.

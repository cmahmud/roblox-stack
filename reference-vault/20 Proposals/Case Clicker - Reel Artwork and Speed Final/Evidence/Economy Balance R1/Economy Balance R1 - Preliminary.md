# Case Clicker economy balance R1 — preliminary, detached

**Do not apply as live settings.** No game, asset permissions, entitlement, provider, or place state changed. The analysis ran locally with standard-library Python. The pinned Virality Gameplay tool separately normalized reviewed Video 8 UI cues in the earlier balance study; those are interface pacing anchors, not drop odds, observed click rates, or player-economy telemetry.

## Verified baseline and evidence

Read-only exact build SHA `10e2512e39ab5fb5e55ed2012da9b9a009fa6bcb194635bc22424dcf64b9cbe3`; exact client source SHA `1dd08d7993725a2cf15b2aa0613fdd53471d253db073962b641fdbc3e7722f0e`. The analyzer parsed the actual place's eight item shards and case config, matching all 1,949 IDs, types, tiers and in-game values and all seven prices, weights and ticket denominators against the prior candidate. Quoted Roblox RAP is not the currency used by either simulator.

- One 10,000 Case-Bux starting grant per local session; empty inventory and zero Tix.
- Click Power starts at 10 Case-Bux per click. Level purchase cost 500 × next rank, adds 5 per click. This is the verified implementation, not a final production price.
- Seven case costs: 25, 75, 150, 350, 750, 1,500, 3,500. Provisional full quicksell returns: 92.08%, 89.47%, 91.27%, 90.49%, 88.57%, 91.67%, 89.91%. No case has a guaranteed positive return.
- One weighted item draw per opening, price × selected quantity, payout × quantity. All first-rebirth profiles begin and remain at Multi-Open level one. The fixture also checks that 100 copies require one draw.
- Normal timer 8.0 s at level 0, minus 0.1 s per speed rank down to 3.0 s at rank 50. Total for all 50: 1,275,000 Case-Bux. Reduced motion's actual animation path is 0.20 s, not an entitlement. Model takes one extra 1.8 s per open for hypothetical interaction, sequential with clicks; these are assumptions.
- At least 1B Case-Bux + unlocked inventory value for the first rebirth. Locked inventory is tracked but does not count. 1B = one Tix; integer remainder carries, and two exact 1.5B rebirths produce 3 Tix. At current 10 Tix cost for Multi-Open rank 2, players rebirthing at exactly the threshold need ten rebirths before rank 2. No production leap is authorized.

## Baseline trial results

80 seeds × five policies, 48 active-hour cap per run. Times are **conditional on reaching** the milestone. They are not measured user play or calendar forecasts.

| Profile, assumed clicks/sec | First rebirth reached | Median active time if reached | Median peak eligible |
|---|---:|---:|---:|
| Sell all, 3.5, prioritize click power | 80/80 | 35.98 h | 1.000B |
| Balanced stacks, 3.2 | 0/80 | not reached | 710.82M |
| First copies + locked upper rarities, 2.5 | 0/80 | not reached | 312,948 |
| Mobile collection, 1.8 | 0/80 | not reached | 107.07M |
| Mixed with reduced motion, 3.2 | 80/80 | 44.56 h | 1.000B |

The baseline click-only benchmark with optimal deterministic upgrade rank and no UI delay is 281,536 clicks: 39.10 h at 2 clicks/s, 22.34 h at 3.5, or 15.64 h at 5. At 3.5 clicks/s the modeled optimum was level 1,411 and lifetime spending 498.08M Case-Bux on Click Power before the first rebirth. Real play often spends time on opening, keeping, interacting, and navigation; the click benchmark is not an all-strategy bound.

The holdout has 32 other seeds × five policies × three curves. The baseline locked collector again failed to reach 1B within the cap, but a deliberately different reserve/click-investment policy with the same lock rules and tables reached 32/32 in 39.43h median. Its per-cycle click action allowance and click-level cap differ; this is not a one-variable causal experiment. It shows a generous cash reserve and clicking can preserve optionality without the user needing to liquidate trophies. Merely giving +10 per Click Power level had a click-only estimate of 11.20 h, but the aggressive collector and mobile still missed the 48h cap. A back-loaded prospective increment had a 7.90h click-only estimate yet also failed those two play styles. Neither curve is recommended for rollout.

## Material threshold interpretation

Styles measure held in-experience inventory value, not the starting wallet and not Roblox RAP. They are dynamic looks, not permanent unlock grants. Locked holdings count for appearance only, not eligible rebirth wealth. Historical swatches are visual evidence, not proof of these thresholds.

- **Wool ≥20:** 15.83% chance to cross on a kept single Common outcome, 76.62% on Uncommon, and 100% chance to reach wool **or higher** from Rare upward. An inexpensive early collection signal, not a wealth sink or final prestige tier.
- **Stone ≥650:** 3.53% chance on Epic, 54.43% Legendary, 92.65% Mythical, 97.06% Ultimate from one kept outcome. Because Ultimate is affordable from the starting wallet, stone is almost immediate when choosing that start. Keep this band if that is intentional; otherwise trial a first stone threshold above the largest single copy, 5,350, and redistribute the remaining stone bands before 12,000. Do not set it based on a wallet floor.
- **Neon ≥12,000:** no single level-one outcome reaches it. Requires at least three maximum-valued keeps, usually more. The trial's mixed and locked-collector retained-neon medians were about 4.95 and 7.54 active minutes. This is tiered collecting flavor; reaching 1B is orders of magnitude later. Top neon 250,000 was a later visual milestone (mixed median 2.60h).
- Sell-all can pass through a look during the reward briefly; this study records **retained** styles after disposition, not temporary activation frames. Raising first-tier caps or unlock permanency was not tested as an implementation.

## Next gated tests before balance changes

1. Pick a first-rebirth target in *active* play time and age cohorts, then collect real Studio interaction and click-time samples without assuming 3.5 clicks/s. Treat video timing as design reference, not as probability telemetry.
2. Simulate a full repeatable click → case → keep/sell → buy-upgrade loop across low click-rate, high click-rate, multiple reserve policies, collector protection and reduced-motion. Tune first upgrade payback and encourage smaller case choice while saving. Keep provisional values, prices and odds versioned; avoid a universal positive-EV money printer.
3. Start the next run with no fresh 10k after rebirth; verify reset, retained locks and Tix, measure time to first genuine whole-Tix Multi-Open purchase, and simulate stack variance. At the same selected quantity all copies come from one draw, so per-asset outcomes covary rather than smoothing like independent draws.
4. Only then consider changes to pace defaults, stone/neon styling, and click curve. Future market/trade and paid features need explicit separate authorization, accounting for fees/liquidity/inflation and rights before they enter data or Studio.

Reproduce: `python3 -B run_balance.py`; `python3 -B compare_candidates.py`. Raw results, source and case/value manifests are kept separately from the application.

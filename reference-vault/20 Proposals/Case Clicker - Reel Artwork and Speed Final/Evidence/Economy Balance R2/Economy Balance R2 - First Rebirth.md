# Economy Balance R2 — first rebirth

**Detached research, not approved live settings.** The main Studio place, item rights, prices, odds, in-game values, equipment, account assets and catalogue were not touched. No T3, paid service or live economy data. Unobtainables remain excluded.

## Recommendation

Test a bounded earn-through-play Click Power bonus in a separate Studio build before tuning prices or odds. Help players keep enough cash for their next upgrade without requiring them to sell trophies. At rank 20 and earlier, ordinary Click Power stays exactly as today. One trial model adds acceleration above rank 20 only to a finite pool of boosted clicks earned from a genuine eligible opening after a collection milestone. The qualification and exact charge values are experiment parameters, not finished design. Don't add an arbitrary lock requirement, reset the 1B threshold or make cases guaranteed-profit.

| Matched policy | Current: reached and median | Candidate: reached and median | Candidate p90 | Median protected IDs |
|---|---:|---:|---:|---:|
| Desktop, sell heavy | 48/48, 36.01h | 48/48, 8.03h | 8.05h | 0.0 |
| Desktop, collector | 0/48, not reached | 48/48, 8.20h | 8.21h | 467.0 |
| Touch, sell heavy | 0/48, not reached | 48/48, 11.98h | 12.02h | 0.0 |
| Touch, collector | 0/48, not reached | 48/48, 12.26h | 12.27h | 486.5 |

6,208 primary simulation trials including alternatives and negative strategies; seeds and all outputs linked below. Times are active modeled hours, not actual playtest or real calendar time. Desk and touch rates were 3.2 and 1.8 taps/sec with fixed action batches, sequential clicking/opening and assumed 1.8s handling per open. Collector keeps first copies and locks upper-tier stacks, including future copies under current rules. Across the modeled resets locked value stays excluded from eligibility, locked stacks survive, and the wallet resets to zero (no extra startup 10k). The median protected ID count is not a design requirement.

## Checks and decisions

- Reserve alone helps collectors catch up but does not solve the grind. A flat +10/rank was still slow on touch. Unconditional acceleration makes clicking-only optimal. A one-off discovery unlock or permanently banked discovery progress still encourages quitting case play after unlocking enough power.
- The repeat-earning candidate's parameters are 30 distinct discoveries across at least four reward rarities, 44 boosted clicks per genuine Epic+ case opening (88 maximum banked), no credit per duplicate or Multi-Open copy, and a post-rank-20 bonus of floor((rank−20)²/24). Ordinary +5/rank still works unboosted. The reserve is a policy used by the model, not an in-game spending lock. See the holdout strategy rows for earliest switches and case-tier-only policies; a small strategy set is not proof of an optimal real-player route. This finalist passed the pace gates and early-stop cases but missed the 1% lower-tier shortcut tolerance: Epic-or-lower was 1.85–1.95% faster than the modeled varied strategy. Treat it as a prototype candidate, not cleared for rollout.
- An independent discount-to-floor trial rounded Common from 25 to 23 and crossed 100% expected payout. Doubling upper-tier weights with or without a price offset changed the matched first rebirth median by under one minute; it did change locked holdings and reward feel. Do not treat old item snapshots as new prices. Baseline returns are 88.57–92.08% of cost, and Ultimate is profitable on 54.42% of single draws despite a negative expected payout of 353.20 Case-Bux per open.
- Keep the current 22 character thresholds and colors for now. A separate 24-seed/style baseline sensitivity showed the first retained reward commonly jumped all five wool colors and into stone (roughly 10s when opening from 10K); Ruby neon took roughly 5–8 active minutes, and Pearl neon was reached in 23/24 balanced desktop, 20/24 locked collector, and 0/24 touch within three hours. If owners want all looks to feel like distinct milestones, prototype that separately against actual cases and inventory value; do not silently tie looks to wallet cash.
- Lower-cadence check with eight fresh seeds each: d18 candidate collector 16.53h at 1 tap/sec with 18-tap batches, 21.37h at 0.75 taps/sec with 12-tap batches, and 12.76h at 1.8 taps/sec with 12-tap batches. Reduced Motion is a separate timing sensitivity; do not convert accessibility settings into a hidden economy requirement. Prove behavior for actual constraints and accessibility before adoption.
- Next playtest: measure the first 15–30 minutes and later representative snapshots in Studio on pointer and touch. Check at least the first case, repeat open, first upgrade, reserve, richest available case vs cheapest eligible case, lock/keep, quote and commit. Separately test time to the first affordable permanent Tix upgrade from the zero-cash rebirth restart. This pass is not a production economy sign-off.

## Evidence and reproduction

- [Primary summary](economy-tuning-r2-summary.csv), [full report](economy-tuning-r2-report.json), [trial data](economy-tuning-r2-trials.jsonl).
- [Verification](Verification.md) distinguishes latest-place verification, drafts and Luau control. The primary archived report originally linked the R1 snapshot; the latest saved local place was also independently checked to have the exact same drop shards and economy client rules (except reel easing).
- From this folder, `python3 -B tune_balance.py --out /path/to/new/scratch` runs the primary study against the current verified saved place; optionally set CC_BALANCE_PLACE to an explicit copy with the same SHA. The comparison scripts next to the note reproduce the independent sensitivity checks. No export or publication.
- Local Virality Gameplay normalized re-reviewed Video 8 frames: reel visible 09:05.0; winner centered 09:09.0; reward 09:09.5; SOLD 09:21.0. Those are visible phase anchors, not a measured original button-to-reward duration, pricing, or user telemetry. A low-holdout p90 spread reflects repeated simulator policy, not guaranteed real-player outcomes.
- Two existing project workers helped; runtime model and effort weren't exposed. Independent review compared paired strategies and computed exact shipped-ticket expectations.


## Follow-up result: tier-graded opening bonus

**Best next Studio prototype, not a release setting:** preserve everything above, but credit 16 boosted clicks from Epic, 28 from Legendary, or 44 from Mythical/Ultimate. Common through Rare grant no extra credit in this experiment. Keep only up to 88 banked, never multiply by Multi-Open quantity, standard Click Power works without charges, charges earned via accepted openings only. The qualification still requires an in-run roster of 30 distinct discoveries in four rarity groups. That requirement, the reserve recommendation, and the charge amounts are themselves hypotheses that need a plain presentation and real player testing.

| 48 holdout seeds per profile | Sell-heavy median | Collector median | Collector p90 |
|---|---:|---:|---:|
| Desktop | 7.16h | 7.31h | 7.32h |
| Touch | 10.60h | 10.83h | 10.85h |

All four reached and modeled a committed first rebirth in all seeds. Collectors held median 452 desktop and 473 touch distinct protected IDs at the simulated reset. None of the 20 tested shortcut **profiles** beat the normal route by more than the 1% tolerance; pure clicking, Common only, Epic-or-lower, or cutting off discovery/opening after 30/100/200/500 are not proven globally optimal strategies. Normal collector still opens roughly 1,405 desktop or 1,811 touch cases; this is the main game-feel risk to measure in real play. The 3,168 supplemental trials reuse the frozen 48 holdout seed range (not new random users) to compare a post-holdout adjustment. Treat as comparative evidence, not a fresh unbiased prediction. The original flat D18 was separately rechecked on 48 untouched seeds and still had the small Epic-only incentive. Independent low-cadence check for the tier-graded version: 16.73h at 1 tap/sec and 21.85h at 0.75 taps/sec (eight seeds each). Run a fresh graded seed set and independent playtests before shipping.

- [Supplemental summary](Tier-graded%20holdout/economy-tuning-r2-summary.csv), [supplemental report](Tier-graded%20holdout/economy-tuning-r2-report.json), and [all supplemental trials](Tier-graded%20holdout/economy-tuning-r2-trials.jsonl).


## Follow-up result: Q3 qualification fix

**Proposed for the Studio prototype, not a release setting.** Keep the tier-graded opening bonus above, but qualify at **30 distinct discoveries across at least 3 rarity groups** instead of 4.
- Charges, the 88 cap, the 16/28/44 credits and the post-rank-20 bonus are unchanged.
- Prices, odds, values, timings, the 10K start and the 1B threshold are unchanged.

**Why:**
- Mythical and Ultimate cases only drop rarities 5–7. Ultimate weights are [0,0,0,0,10,27,63].
- A player who only opens those cases sees 3 rarity groups and can never meet the 4-group rule.
- In the batch sweep, 132 or more taps between opens kept the greedy model opening only top cases. It never qualified: 0/48. Desktop took 30.1–40.6 h, and touch didn't reach rebirth within 48 h.

**Simulation results** (detached; modeled active hours, not player data). The tier-graded code was rebuilt and reproduced the archived holdout exactly (240/240) before any new run. Two fresh seed sets were used, 905000–905047 and 906000–906047.
- **Normal profiles are identical:** desktop sell 7.15 h, desktop collect 7.31 h, touch sell 10.59 h, touch collect 10.83 h. Normal players already qualify at about 11–12 minutes.
- **The lockout is gone:**
  - desktop collector at 132 / 200 / 400 taps between opens: 13.82 / 18.78 / 30.63 h, 48/48 qualified;
  - touch collector at 132 / 200 taps: 23.17 / 32.11 h.
- **No new shortcut:** 0 of 40 shortcut runs (20 profiles × 2 seed sets) beat normal by more than 1%.
- **Unchanged:** the Mythical cap and Reduced Motion rows.
- **Alternatives:** dropping the rarity requirement entirely gave identical results; "4 groups or 60 discoveries" also worked but qualified about twice as late. Q3 is the smallest change.

**Still open:**
- Long tap runs between opens stay slow because charges are wasted against the 88 cap. At 132 taps, desktop takes 13.82 h, +89% over 7.31 h.
- The candidate is near its modeled pace only at about 26–44 taps between opens:
  - desktop: 12 taps +41%, 60 taps +15%, 88 taps +42%;
  - touch: 12 taps +20%, 60 taps +22%, 88 taps +57%.
- A Mythical cap is 0.0–0.7% faster than allowing Ultimate, so the Ultimate share comes from the model's greedy case choice, not from bonus pressure.
- **What the playtest should measure:**
  - real players' taps between opens;
  - whether they understand when the bonus is earned and spent;
  - Reduced Motion parity (22% faster in the model).

- [R2b results](R2b%20Mythical%20cap%20and%20batch%20length/R2b%20-%20Results.md), with worker code, trials, reproduction checks and checksums in its subfolders. The pre-edit copy of this note is in the R2b folder (`7be47d9a…`).

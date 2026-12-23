# R2b: Mythical cap and batch length (tier-graded D18)

Detached simulation run on 2026-12-19 at the owner's request. No build, economy, Studio or existing R2 file was changed; the R2 SHA256SUMS still verify. Times are modeled active hours, not player data. Inputs are the same as R2:
- place `7ed090bf…`, item table `0e96fde1…`
- 10K start, 1B rebirth threshold, 8→3 s openings, prices and odds unchanged

## Reproduction
The archived `tune_balance.py` did not contain the 16/28/44 graded charge. Three Helium (medium) workers each rebuilt it independently in their own folders:
- Epic 16, Legendary 28, Mythical/Ultimate 44 boosted clicks
- credited only after qualification
- 88-click bank cap

Each rebuild reproduced the archived `Tier-graded holdout` trials exactly on seeds 784100–784147: W1 240/240, W2 96/96, W3 144/144. The fields compared were quote time, opens, boosted taps used, case counts and click rank. New runs used fresh seeds 905000–905047 as well as the holdout seeds. Overlapping rows agree across workers.

## Tier cap (W1)
| Profile | Legendary cap | Mythical cap | Normal (Ultimate allowed) |
|---|---:|---:|---:|
| Desktop collector | 8.28 h (+13.3%) | 7.26 h (−0.7%) | 7.31 h |
| Desktop seller | 8.21 h (+14.8%) | 7.15 h (−0.1%) | 7.15 h |
| Touch collector | 11.30 h (+4.4%) | 10.76 h (−0.6%) | 10.83 h |
| Touch seller | 11.20 h (+5.8%) | 10.59 h (−0.0%) | 10.59 h |

Fresh seeds are shown; holdout seeds agree within 0.04 pp.
- The Mythical cap is never more than 1% faster than normal, so the shortcut tolerance holds.
- Mythical-capped collectors keep about 317 protected IDs instead of 452.
- Under the existing rules, the Mythical cap still doesn't reach rebirth for collectors or touch players within 48 h.

## Taps between opens (W2 desktop, W3 touch; graded D18, fresh seeds)
| Taps between opens | Desktop collector | Desktop seller | Touch collector | Touch seller |
|---:|---:|---:|---:|---:|
| 12 | 10.30 h (+41%) | 10.08 h (+41%) | 13.03 h (+20%) | 12.75 h (+20%) |
| 18 | | | 11.42 h (+5%) | 11.18 h (+6%) |
| 26 | 7.66 h (+5%) | 7.48 h (+5%) | **10.83 h** | **10.59 h** |
| 38 | **7.31 h** | **7.15 h** | | |
| 44 | 7.33 h (+0.3%) | 7.18 h (+0.4%) | 11.14 h (+3%) | 10.93 h (+3%) |
| 60 | 8.40 h (+15%) | 8.24 h (+15%) | 13.24 h (+22%) | 12.99 h (+23%) |
| 88 | 10.41 h (+42%) | 10.31 h (+44%) | 16.99 h (+57%) | 16.83 h (+59%) |
| 132 | 30.11 h, no bonus | 29.98 h, no bonus | not reached in 48 h | not reached in 48 h |
| 200 | 32.83 h, no bonus | 32.74 h, no bonus | not reached in 48 h | not reached in 48 h |
| 400 | 40.61 h, no bonus | 40.54 h, no bonus | | |

Bold marks each profile's default setting.

**The 132+ cliff is a qualification failure, not charge exhaustion.**
- At 132 or more taps between opens, the greedy rule can always afford Ultimate, so the bot opens only Ultimate or Mythical cases.
- Those cases only drop rarities 5–7 (the Ultimate weights are [0,0,0,0,10,27,63]). The bot sees just 3 rarity groups, so it never meets the "4 rarity groups" requirement: 0/48 qualified, median 3 rarities.
- The Mythical cap doesn't help: desktop collector at 132 taps with the Mythical cap took 30.02 h.

## Mythical cap × taps between opens (W3)
| | Desktop collector, 38 taps | Desktop collector, 132 taps | Touch collector, 26 taps | Touch collector, 88 taps |
|---|---:|---:|---:|---:|
| Mythical cap | 7.26 h (−0.7%) | 30.02 h | 10.76 h (−0.6%) | 16.92 h |
| Normal | 7.31 h | 30.11 h | 10.83 h | 16.99 h |

## Files
- Each worker folder has its modified `tune_balance.py`, driver, `reproduction_check.json`, `trials.jsonl`, `summary.csv`, `README.md` and `SHA256SUMS.txt`.
- W2 changed one input path in its local `run_balance.py` copy; W1 and W3 symlinked `Inputs/` to `R2/Inputs/`.
- Total simulation time was under 10 s per worker.

## Qualification fix (W4)
Run on 2026-12-19 by the same Helium worker, starting from its verified W1 code. That code reproduced the archive 240/240 again. Seed sets: fresh 905000–905047 and 906000–906047; both gave the same results to within 0.01 h.

Variants, all tier-graded D18; only qualification changes:
- Q4 = current rule (30 discoveries, ≥4 rarity groups)
- Q3 = ≥3 rarity groups
- Q1 = no rarity requirement
- Q4or60 = Q4 or ≥60 discoveries

| | Q4 | Q3 | Q1 | Q4or60 |
|---|---:|---:|---:|---:|
| Normal profiles (desk/touch, sell/collect) | 7.15 / 7.31 / 10.59 / 10.83 h | identical | identical | identical |
| Desktop collector, 132 taps between opens | 30.11 h, 0/48 qualified | 13.82 h, 48/48 (qualifies at 0.42 h) | same as Q3 | 13.82 h (qualifies at 0.89 h) |
| Desktop collector, 200 / 400 taps | 32.83 / 40.61 h | 18.78 / 30.63 h | same | 18.78 / 30.63 h |
| Touch collector, 132 / 200 taps | not reached in 48 h | 23.17 / 32.11 h | same | 23.18 / 32.11 h |
| Shortcut audit (20 profiles × 2 seed sets) | 0/40 fail | 0/40 fail | 0/40 fail | 0/40 fail |
| Mythical cap, Reduced Motion | | identical across variants | | |

- Every fix removes the cliff. None changes normal play, because normal players already meet the 4-group rule and qualify at about 11–12 minutes (median 0.18–0.21 h).
- No fix opens a shortcut. The fastest shortcut is still `touch_collect_epic_or_lower` at 1.34× normal, i.e. slower.
- Long tap runs stay slow (+89% at 132 taps on desktop) because charges are wasted against the 88 cap. That's a pacing effect, not a lockout.
- Q3 and Q1 produced identical results on every row tested.

# R2b Mythical Cap and Batch Length — W3 Touch Batch and Interaction

Research-only detached economy simulations using `graded_earned_d18` (and `existing` control). No existing files modified, no Studio opened, no network used, no prices/odds/item values/timings/start/threshold changed. No recommendations included.

## Inputs and Verification

- Place copy: `/private/tmp/r2b_w3/place.rbxlx`
  - SHA-256: `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` (verified)
- Item table: `Inputs/candidate-item-economy.csv` (via read-only symlink to `R2/Inputs`)
  - SHA-256: `0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc` (verified)
- Archived comparison source: `R2/Tier-graded holdout/economy-tuning-r2-trials.jsonl`
- Seeds:
  - Holdout: `784100..784147` (48 seeds)
  - Fresh: `905000..905047` (48 seeds; full count retained because timing probe projected ~1.7 s total with 3 workers)

## Changes in Local Copy of `tune_balance.py`

1. Added `graded_charge: bool = False` to `Lever`.
2. Added `Lever("graded_earned_d18", reserve=True, divisor=18, discovery_only=True, earned_boost_taps=44, graded_charge=True)` to `LEVERS`.
3. Updated the charge rule at `if lever.earned_boost_taps and qualification is not None and case>=3:` so that when `lever.graded_charge` is set, the credit is `16` for case index `3`, `28` for index `4`, and `44` for index `5` or `6`. Cap remains `lever.earned_boost_taps * 2` (`88`). Unchanged otherwise.

## Commands Run

```bash
OUT="~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W3 touch batch and interaction"

# Step 2: reproduction check
CC_BALANCE_PLACE=/private/tmp/r2b_w3/place.rbxlx python3 -B "$OUT/driver_w3.py" --mode repro

# Step 3: timing probe (1 config, 48 seeds)
CC_BALANCE_PLACE=/private/tmp/r2b_w3/place.rbxlx python3 -B "$OUT/driver_w3.py" --mode time

# Step 3: full run (32 configs, 48 seeds each, 3 processes)
CC_BALANCE_PLACE=/private/tmp/r2b_w3/place.rbxlx python3 -B "$OUT/driver_w3.py" --mode run --fresh-count 48
```

## Timings

| Phase | Elapsed (s) |
| --- | ---: |
| Reproduction check (144 trials) | 0.538 |
| Timing probe (`touch_collect_b26`, 48 seeds) | 0.162 |
| Part A (22 configs, 3 workers) | 2.198 |
| Part B (6 configs, 3 workers) | 0.438 |
| Holdout comparability (4 configs, 3 workers) | 0.830 |
| **Total simulation run (32 configs, 1,536 trials)** | **3.467** |

## Reproduction Check (`reproduction_check.json`)

- Result: **PASS**
- Lever: `graded_earned_d18`
- Seeds: `784100..784147` (48 seeds)
- Fields compared: `quoteSeconds`, `opens`, `boostTapsUsed`, `caseCounts`, `clickRank`
- Exact matches: **144 / 144** (0 missing, 0 mismatches)
  - `touch_sell`: 48 checked, 0 mismatches
  - `touch_collect`: 48 checked, 0 mismatches
  - `touch_collect_epic_or_lower`: 48 checked, 0 mismatches

## Results Table (`summary.csv`)

Reference for `pct_vs_reference`: same `seedSet`, same `lever`, same profile (`touch_collect`, `touch_sell`, or `desk_collect`) at default batch (`26` touch, `38` desk) and `max_case = 6`.

| seedSet | lever | policy | max_case | click_batch | reached | trials | p50_h | p90_h | median_opens | median_seconds_per_open | median boost share | median caseCounts | pct_vs_reference |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| fresh | existing | touch_collect_b12 | 6 | 12 | 0 | 48 | — | — | 10558.0 | 16.367 | 0.0000 | [0.0, 0.0, 355.0, 1292.0, 7877.5, 1026.0, 1.0] | — |
| fresh | existing | touch_sell_b12 | 6 | 12 | 0 | 48 | — | — | 13969.0 | 12.370 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 78.0, 13886.0] | — |
| fresh | existing | touch_collect_b26 | 6 | 26 | 0 | 48 | — | — | 7157.0 | 24.144 | 0.0000 | [0.0, 0.0, 0.0, 274.5, 4198.5, 2691.5, 1.0] | — |
| fresh | existing | touch_sell_b26 | 6 | 26 | 0 | 48 | — | — | 8642.5 | 19.994 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 16.0, 8626.0] | — |
| fresh | existing | touch_collect_b200 | 6 | 200 | 0 | 48 | — | — | 1478.0 | 116.915 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 1476.0] | — |
| fresh | existing | touch_sell_b200 | 6 | 200 | 0 | 48 | — | — | 1479.0 | 116.836 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1479.0] | — |
| fresh | graded_earned_d18 | touch_collect_b12 | 6 | 12 | 48 | 48 | 13.0277 | 13.1050 | 3390.0 | 13.841 | 0.7583 | [1416.0, 13.0, 27.0, 35.0, 50.5, 75.0, 1772.5] | +20.29% |
| fresh | graded_earned_d18 | touch_sell_b12 | 6 | 12 | 48 | 48 | 12.7480 | 12.8314 | 3321.5 | 13.814 | 0.7724 | [1351.5, 9.0, 23.0, 39.5, 49.0, 73.5, 1779.0] | +20.40% |
| fresh | graded_earned_d18 | touch_collect_b18 | 6 | 18 | 48 | 48 | 11.4231 | 11.4579 | 2392.0 | 17.191 | 0.7954 | [740.0, 7.0, 17.0, 25.0, 40.0, 75.5, 1488.0] | +5.48% |
| fresh | graded_earned_d18 | touch_sell_b18 | 6 | 18 | 48 | 48 | 11.1763 | 11.2347 | 2345.0 | 17.154 | 0.8098 | [692.0, 6.0, 15.5, 25.0, 41.0, 70.0, 1496.0] | +5.56% |
| fresh | graded_earned_d18 | touch_collect_b26 | 6 | 26 | 48 | 48 | 10.8298 | 10.8505 | 1811.0 | 21.531 | 0.8234 | [394.0, 4.5, 7.0, 21.0, 40.0, 59.0, 1285.0] | +0.00% |
| fresh | graded_earned_d18 | touch_sell_b26 | 6 | 26 | 48 | 48 | 10.5876 | 10.6326 | 1775.0 | 21.479 | 0.8337 | [360.0, 4.0, 11.0, 22.0, 36.0, 53.0, 1289.0] | +0.00% |
| fresh | graded_earned_d18 | touch_collect_b44 | 6 | 44 | 48 | 48 | 11.1407 | 11.1696 | 1284.0 | 31.234 | 0.8596 | [140.0, 4.0, 13.0, 12.0, 21.0, 45.0, 1050.0] | +2.87% |
| fresh | graded_earned_d18 | touch_sell_b44 | 6 | 44 | 48 | 48 | 10.9286 | 10.9640 | 1262.0 | 31.173 | 0.8771 | [120.0, 2.0, 6.0, 12.0, 20.0, 44.0, 1057.0] | +3.22% |
| fresh | graded_earned_d18 | touch_collect_b60 | 6 | 60 | 48 | 48 | 13.2370 | 13.2483 | 1194.0 | 39.911 | 0.6729 | [67.0, 3.0, 4.0, 5.0, 14.0, 35.0, 1065.0] | +22.23% |
| fresh | graded_earned_d18 | touch_sell_b60 | 6 | 60 | 48 | 48 | 12.9932 | 13.0159 | 1174.0 | 39.846 | 0.6836 | [49.0, 1.0, 3.0, 6.5, 14.0, 35.0, 1064.5] | +22.72% |
| fresh | graded_earned_d18 | touch_collect_b88 | 6 | 88 | 48 | 48 | 16.9886 | 16.9890 | 1108.0 | 55.198 | 0.4816 | [13.0, 1.0, 2.0, 10.0, 8.0, 22.0, 1052.0] | +56.87% |
| fresh | graded_earned_d18 | touch_sell_b88 | 6 | 88 | 48 | 48 | 16.8318 | 16.8474 | 1099.0 | 55.132 | 0.4844 | [4.0, 0.0, 1.0, 3.5, 6.0, 21.0, 1062.0] | +58.98% |
| fresh | graded_earned_d18 | touch_collect_b132 | 6 | 132 | 0 | 48 | — | — | 2189.0 | 78.940 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 10.0, 2179.0] | — |
| fresh | graded_earned_d18 | touch_sell_b132 | 6 | 132 | 0 | 48 | — | — | 2190.0 | 78.904 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2190.0] | — |
| fresh | graded_earned_d18 | touch_collect_b200 | 6 | 200 | 0 | 48 | — | — | 1479.0 | 116.836 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1478.0] | — |
| fresh | graded_earned_d18 | touch_sell_b200 | 6 | 200 | 0 | 48 | — | — | 1479.0 | 116.836 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1479.0] | — |
| fresh | graded_earned_d18 | touch_collect_b26_c5 | 5 | 26 | 48 | 48 | 10.7608 | 10.7896 | 1800.0 | 21.517 | 0.8255 | [385.0, 2.0, 8.0, 19.0, 45.0, 1340.0, 0.0] | -0.64% |
| fresh | graded_earned_d18 | desk_collect_b38_c5 | 5 | 38 | 48 | 48 | 7.2610 | 7.2778 | 1397.0 | 18.714 | 0.8587 | [182.5, 3.0, 7.0, 12.0, 19.0, 1172.0, 0.0] | -0.67% |
| fresh | graded_earned_d18 | touch_collect_b88_c5 | 5 | 88 | 48 | 48 | 16.9194 | 16.9196 | 1104.0 | 55.172 | 0.4831 | [11.0, 1.0, 4.0, 5.0, 6.0, 1077.0, 0.0] | +56.23% |
| fresh | graded_earned_d18 | desk_collect_b132_c5 | 5 | 132 | 48 | 48 | 30.0235 | 30.0238 | 2310.0 | 46.790 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 2310.0, 0.0] | +310.71% |
| fresh | graded_earned_d18 | desk_collect_b38 | 6 | 38 | 48 | 48 | 7.3102 | 7.3222 | 1405.0 | 18.731 | 0.8534 | [191.0, 6.0, 5.0, 11.0, 23.0, 55.0, 1113.0] | +0.00% |
| fresh | graded_earned_d18 | desk_collect_b132 | 6 | 132 | 48 | 48 | 30.1141 | 30.1142 | 2316.0 | 46.809 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 10.0, 2306.0] | +311.94% |
| holdout | existing | touch_collect_b26 | 6 | 26 | 0 | 48 | — | — | 7157.0 | 24.144 | 0.0000 | [0.0, 0.0, 0.0, 245.0, 4204.5, 2704.0, 1.0] | — |
| holdout | existing | touch_sell_b26 | 6 | 26 | 0 | 48 | — | — | 8643.0 | 19.993 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 15.0, 8629.5] | — |
| holdout | graded_earned_d18 | touch_collect_b26 | 6 | 26 | 48 | 48 | 10.8331 | 10.8509 | 1811.0 | 21.530 | 0.8230 | [395.0, 4.0, 7.0, 20.0, 40.5, 57.5, 1286.0] | +0.00% |
| holdout | graded_earned_d18 | touch_sell_b26 | 6 | 26 | 48 | 48 | 10.5967 | 10.6283 | 1776.0 | 21.480 | 0.8338 | [360.5, 4.0, 11.0, 22.0, 37.0, 51.0, 1290.0] | +0.00% |

## Notes / Deviations

- `Inputs/` inside the W3 folder is a read-only symlink to `R2/Inputs/` so the unmodified `run_balance.py` resolves `CAL = HERE/"Inputs"` directly.
- For Part B (`touch_collect`, `max_case = 6`, `click_batch in {26, 88}`), the rows are identical to Part A (`touch_collect_b26` and `touch_collect_b88`) and were not duplicated in `trials.jsonl` or `summary.csv`.
- No recommendations are included per brief.

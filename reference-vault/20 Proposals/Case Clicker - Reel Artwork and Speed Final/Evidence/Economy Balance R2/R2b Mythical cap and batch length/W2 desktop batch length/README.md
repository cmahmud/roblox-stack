# W2 — Desktop Batch Length Sweep (Economy Balance R2b)

Detached research simulation using a local copy of `Economy Balance R2` (`tune_balance.py`, `run_balance.py`) with no edits to original files, no Studio access, and no network access.

## Inputs & Integrity

- Place copy: `/private/tmp/r2b_w2/place.rbxlx`
  - SHA-256: `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` (matches expected)
- Item table (`R2/Inputs/candidate-item-economy.csv`):
  - SHA-256: `0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc` (matches expected)
- `TicketDeckV4` source SHA-256: `a59b73089be87b42972969d24554ec7ad5b2191a5a16278f57c781580d989e8e`

## Modifications to Local Copies

- `run_balance.py`: line 15 changed `CAL=HERE/"Inputs"` to `CAL=HERE.parent.parent/"Inputs"` so it reads the read-only `R2/Inputs/` directory directly without duplicating input files.
- `tune_balance.py`:
  1. Added `graded_charge:bool=False` to `Lever`.
  2. Added `Lever("graded_earned_d18",reserve=True,divisor=18,discovery_only=True,earned_boost_taps=44,graded_charge=True)` to `LEVERS`.
  3. Updated the charge rule at `if lever.earned_boost_taps and qualification is not None and case>=3:` so when `lever.graded_charge` is `True`, credit is `16` (case 3 / Epic), `28` (case 4 / Legendary), or `lever.earned_boost_taps` (`44`, cases 5–6 / Mythical–Ultimate). Cap remains `lever.earned_boost_taps * 2` (`88`).

## Exact Commands

```bash
OUT="~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W2 desktop batch length"

# Step 2: reproduction check
CC_BALANCE_PLACE=/private/tmp/r2b_w2/place.rbxlx python3 -B "$OUT/repro_check.py"

# Step 3: time one config (desk_collect_b88, 48 fresh seeds)
CC_BALANCE_PLACE=/private/tmp/r2b_w2/place.rbxlx python3 -B "$OUT/run_w2.py" --time-one

# Step 3: full sweep (28 configs x 48 seeds = 1,344 trials, 3 worker processes)
CC_BALANCE_PLACE=/private/tmp/r2b_w2/place.rbxlx python3 -B "$OUT/run_w2.py" --workers 3
```

## Step 2 — Reproduction Check

- Result: **PASS** (`reproduction_check.json`)
- Archive: `R2/Tier-graded holdout/economy-tuning-r2-trials.jsonl`
- Lever: `graded_earned_d18`
- Profiles: `desk_sell`, `desk_collect`
- Seeds: `784100..784147` (48 seeds per profile)
- Trials compared: `96`
- Fields compared: `quoteSeconds`, `opens`, `boostTapsUsed`, `caseCounts`, `clickRank`
- Mismatches: `0`
- Elapsed: `2.463 s`

## Step 3 — Timings

- Single-config timing (`desk_collect_b88`, 48 fresh seeds): `0.097 s` (`2.213 s` provenance check; projected `2.72 s` serial / `0.91 s` with 3 workers for 28 configs). All 48 fresh seeds kept.
- Full sweep (`run_meta.json`):
  - Workers: `3`
  - Configs: `28` (`1,344` trials total)
  - Provenance check: `2.126 s`
  - Simulation wall time: `2.836 s`
  - Total elapsed: `4.97 s`

## Parameters

- Tap rate: `Fraction(16, 5)` (3.2 taps/s)
- `click_batch`:
  - `graded_earned_d18`: `{12, 26, 38, 44, 60, 88, 132, 200, 400}`
  - `existing`: `{12, 38, 200}`
- Profiles: `desk_collect` (`hold=True`), `desk_sell` (`hold=False`)
- Seed sets:
  - `fresh`: `905000..905047` (48 seeds)
  - `holdout`: `784100..784147` (48 seeds, `click_batch=38` only)

## Results Table

| seedSet | lever | policy | click_batch | reached | trials | p50_h | p90_h | median_opens | median_seconds_per_open | median_boost_share | median_caseCounts | pct_vs_b38 |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| fresh | graded_earned_d18 | desk_collect_b12 | 12 | 48 | 48 | 10.3029 | 10.3659 | 3409.0 | 10.8854 | 0.7597 | [1416.0, 13.0, 27.0, 35.0, 50.5, 75.0, 1792.0] | +40.94% |
| fresh | graded_earned_d18 | desk_sell_b12 | 12 | 48 | 48 | 10.0806 | 10.1478 | 3342.0 | 10.8561 | 0.7738 | [1351.5, 9.0, 23.0, 39.5, 49.0, 73.5, 1799.5] | +40.93% |
| fresh | graded_earned_d18 | desk_collect_b26 | 26 | 48 | 48 | 7.6553 | 7.6698 | 1815.0 | 15.1870 | 0.8239 | [394.0, 4.5, 7.0, 21.0, 40.0, 59.0, 1289.0] | +4.72% |
| fresh | graded_earned_d18 | desk_sell_b26 | 26 | 48 | 48 | 7.4787 | 7.5113 | 1779.0 | 15.1376 | 0.8341 | [360.0, 4.0, 11.0, 22.0, 36.0, 53.0, 1292.5] | +4.56% |
| fresh | graded_earned_d18 | desk_collect_b38 | 38 | 48 | 48 | 7.3102 | 7.3222 | 1405.0 | 18.7313 | 0.8534 | [191.0, 6.0, 5.0, 11.0, 23.0, 55.0, 1113.0] | +0.00% |
| fresh | graded_earned_d18 | desk_sell_b38 | 38 | 48 | 48 | 7.1527 | 7.1724 | 1379.0 | 18.6748 | 0.8691 | [165.0, 2.0, 6.0, 11.0, 23.5, 45.5, 1123.0] | +0.00% |
| fresh | graded_earned_d18 | desk_collect_b44 | 44 | 48 | 48 | 7.3283 | 7.3484 | 1285.0 | 20.5296 | 0.8598 | [140.0, 4.0, 13.0, 12.0, 21.0, 45.0, 1051.0] | +0.25% |
| fresh | graded_earned_d18 | desk_sell_b44 | 44 | 48 | 48 | 7.1822 | 7.2056 | 1263.0 | 20.4692 | 0.8772 | [120.0, 2.0, 6.0, 12.0, 20.0, 44.0, 1058.0] | +0.41% |
| fresh | graded_earned_d18 | desk_collect_b60 | 60 | 48 | 48 | 8.4047 | 8.4118 | 1195.0 | 25.3205 | 0.6730 | [67.0, 3.0, 4.0, 5.0, 14.0, 35.0, 1066.0] | +14.97% |
| fresh | graded_earned_d18 | desk_sell_b60 | 60 | 48 | 48 | 8.2427 | 8.2569 | 1175.0 | 25.2538 | 0.6837 | [49.0, 1.0, 3.0, 6.5, 14.0, 35.0, 1066.0] | +15.24% |
| fresh | graded_earned_d18 | desk_collect_b88 | 88 | 48 | 48 | 10.4127 | 10.4131 | 1109.0 | 33.8014 | 0.4816 | [13.0, 1.0, 2.0, 10.0, 8.0, 22.0, 1053.0] | +42.44% |
| fresh | graded_earned_d18 | desk_sell_b88 | 88 | 48 | 48 | 10.3096 | 10.3195 | 1100.0 | 33.7385 | 0.4843 | [4.0, 0.0, 1.0, 3.5, 6.0, 21.0, 1063.0] | +44.14% |
| fresh | graded_earned_d18 | desk_collect_b132 | 132 | 48 | 48 | 30.1141 | 30.1142 | 2316.0 | 46.8094 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 10.0, 2306.0] | +311.94% |
| fresh | graded_earned_d18 | desk_sell_b132 | 132 | 48 | 48 | 29.9804 | 29.9832 | 2307.0 | 46.7832 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2307.0] | +319.15% |
| fresh | graded_earned_d18 | desk_collect_b200 | 200 | 48 | 48 | 32.8346 | 32.8348 | 1736.0 | 68.0902 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1735.0] | +349.16% |
| fresh | graded_earned_d18 | desk_sell_b200 | 200 | 48 | 48 | 32.7382 | 32.7403 | 1731.0 | 68.0863 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1731.0] | +357.70% |
| fresh | graded_earned_d18 | desk_collect_b400 | 400 | 48 | 48 | 40.6116 | 40.6119 | 1119.0 | 130.6540 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1119.0] | +455.54% |
| fresh | graded_earned_d18 | desk_sell_b400 | 400 | 48 | 48 | 40.5398 | 40.5412 | 1117.0 | 130.6565 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1117.0] | +466.78% |
| fresh | existing | desk_collect_b12 | 12 | 0 | 48 | — | — | 12847.0 | — | 0.0000 | [0.0, 0.0, 355.0, 1327.0, 9853.0, 1312.0, 1.0] | — |
| fresh | existing | desk_sell_b12 | 12 | 0 | 48 | — | — | 18736.0 | — | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 78.0, 18651.5] | — |
| fresh | existing | desk_collect_b38 | 38 | 0 | 48 | — | — | 8009.0 | — | 0.0000 | [0.0, 0.0, 0.0, 44.0, 2814.0, 5154.0, 1.0] | — |
| fresh | existing | desk_sell_b38 | 38 | 48 | 48 | 36.0133 | 36.0746 | 7483.5 | 17.3261 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 5.5, 7476.0] | +0.00% |
| fresh | existing | desk_collect_b200 | 200 | 48 | 48 | 33.0749 | 33.0751 | 1748.0 | 68.1176 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 1746.0] | — |
| fresh | existing | desk_sell_b200 | 200 | 48 | 48 | 32.7390 | 32.7591 | 1731.0 | 68.0874 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1731.0] | -9.09% |
| holdout | graded_earned_d18 | desk_collect_b38 | 38 | 48 | 48 | 7.3107 | 7.3181 | 1405.0 | 18.7322 | 0.8531 | [191.0, 6.0, 5.0, 11.0, 23.0, 53.0, 1113.5] | +0.00% |
| holdout | graded_earned_d18 | desk_sell_b38 | 38 | 48 | 48 | 7.1553 | 7.1767 | 1380.0 | 18.6748 | 0.8682 | [166.0, 2.0, 6.0, 14.0, 24.0, 45.0, 1123.0] | +0.00% |
| holdout | existing | desk_collect_b38 | 38 | 0 | 48 | — | — | 8009.0 | — | 0.0000 | [0.0, 0.0, 0.0, 45.5, 2811.0, 5154.5, 1.0] | — |
| holdout | existing | desk_sell_b38 | 38 | 48 | 48 | 36.0095 | 36.0552 | 7483.0 | 17.3249 | 0.0000 | [0.0, 0.0, 0.0, 0.0, 0.0, 5.5, 7476.0] | +0.00% |

## Files

- `tune_balance.py` — local copy with `graded_charge` reconstructed
- `run_balance.py` — local copy with `CAL` pointed to `R2/Inputs`
- `repro_check.py` — Step 2 reproduction checker
- `reproduction_check.json` — Step 2 exact-match result
- `run_w2.py` — Step 3 sweep driver
- `run_meta.json` — Step 3 timings and provenance SHAs
- `trials.jsonl` — 1,344 trial records with `seedSet` and `clickBatch`
- `summary.csv` — aggregated summary table
- `SHA256SUMS.txt` — checksums for all files in this folder

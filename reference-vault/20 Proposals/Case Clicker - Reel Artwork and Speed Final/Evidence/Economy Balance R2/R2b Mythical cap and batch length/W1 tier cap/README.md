# Economy Balance R2b — W1 Tier Cap

## Setup & Integrity
- Place copy: `/private/tmp/r2b_w1/place.rbxlx`
- Place SHA-256: `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` (verified)
- Item table SHA-256 (`candidate-item-economy.csv`): `0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc` (verified via `run_balance.prove_sources`)
- Local `Inputs` symlinked to `../../Inputs`; `run_balance.py` unmodified.
- Local `tune_balance.py` modified to add `graded_charge: bool = False`, lever `graded_earned_d18` (`reserve=True, divisor=18, discovery_only=True, earned_boost_taps=44, graded_charge=True`), and graded charge rule (`case==3 -> 16`, `case==4 -> 28`, `case>=5 -> 44`, cap `earned_boost_taps*2 = 88`).

## Exact Commands
```bash
OUT="~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W1 tier cap"
CC_BALANCE_PLACE=/private/tmp/r2b_w1/place.rbxlx python3 -B "$OUT/run_w1.py" --repro
CC_BALANCE_PLACE=/private/tmp/r2b_w1/place.rbxlx python3 -B "$OUT/run_w1.py" --time-one
CC_BALANCE_PLACE=/private/tmp/r2b_w1/place.rbxlx python3 -B "$OUT/run_w1.py" --run --fresh-count 48
```

## Timings
- Step 2 reproduction check (240 trials): `2.962s`
- Single-config probe (`graded_earned_d18`, `desk_collect`, `max_case=6`, 48 seeds): `0.12s`
- Step 3 full batch (32 configs, 48 holdout seeds `784100..784147` + 48 fresh seeds `905000..905047`, 1,536 trials, `max_workers=3`): `5.17s` (`0.09 min`)

## Reproduction Check (Step 2)
- Status: **PASS** (240 / 240 exact matches, 0 mismatches, 0 missing archived rows, 0 duplicate archived rows skipped)
- Lever: `graded_earned_d18`
- Policies: `desk_sell`, `desk_collect`, `touch_sell`, `touch_collect`, `desk_collect_epic_or_lower` (`max_case=3`)
- Seeds: `784100..784147`
- Fields compared: `quoteSeconds`, `opens`, `boostTapsUsed`, `caseCounts`, `clickRank`
- Details: [reproduction_check.json](reproduction_check.json)

## Results Summary

| seedSet | lever | policy | max_case | reached/trials | p50_h | p90_h | median_opens | median_boost/paid | pct_vs_normal | beats_1pct_tolerance |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| holdout | graded_earned_d18 | desk_collect | 4 | 48/48 | 8.2781 | 8.2929 | 1592.0 | 37059.5/60485.0 | +13.233 | false |
| holdout | graded_earned_d18 | desk_collect | 5 | 48/48 | 7.2587 | 7.2734 | 1396.0 | 45560.0/53037.0 | -0.711 | false |
| holdout | graded_earned_d18 | desk_collect | 6 | 48/48 | 7.3107 | 7.3181 | 1405.0 | 45528.0/53364.0 | +0.000 | false |
| holdout | graded_earned_d18 | desk_sell | 4 | 48/48 | 8.2114 | 8.2379 | 1581.0 | 37004.0/60046.5 | +14.758 | false |
| holdout | graded_earned_d18 | desk_sell | 5 | 48/48 | 7.1464 | 7.1695 | 1378.0 | 45460.5/52334.5 | -0.125 | false |
| holdout | graded_earned_d18 | desk_sell | 6 | 48/48 | 7.1553 | 7.1767 | 1380.0 | 45487.0/52410.0 | +0.000 | false |
| holdout | graded_earned_d18 | touch_collect | 4 | 48/48 | 11.3029 | 11.3439 | 1888.0 | 36300.0/49085.0 | +4.337 | false |
| holdout | graded_earned_d18 | touch_collect | 5 | 48/48 | 10.7596 | 10.7923 | 1800.0 | 38597.5/46788.0 | -0.678 | false |
| holdout | graded_earned_d18 | touch_collect | 6 | 48/48 | 10.8331 | 10.8509 | 1811.0 | 38738.5/47072.5 | +0.000 | false |
| holdout | graded_earned_d18 | touch_sell | 4 | 48/48 | 11.2043 | 11.2316 | 1873.5 | 36200.5/48700.5 | +5.734 | false |
| holdout | graded_earned_d18 | touch_sell | 5 | 48/48 | 10.5877 | 10.6154 | 1774.0 | 38482.5/46099.0 | -0.085 | false |
| holdout | graded_earned_d18 | touch_sell | 6 | 48/48 | 10.5967 | 10.6283 | 1776.0 | 38489.0/46158.0 | +0.000 | false |
| holdout | existing | desk_collect | 5 | 0/48 | — | — | 8009.0 | 0.0/304347.0 | — | — |
| holdout | existing | desk_sell | 5 | 48/48 | 35.8719 | 35.9013 | 7454.0 | 0.0/283225.5 | +401.330 | false |
| holdout | existing | touch_collect | 5 | 0/48 | — | — | 7157.0 | 0.0/186071.0 | — | — |
| holdout | existing | touch_sell | 5 | 0/48 | — | — | 8645.0 | 0.0/224764.5 | — | — |
| fresh | graded_earned_d18 | desk_collect | 4 | 48/48 | 8.2804 | 8.299 | 1593.0 | 37063.0/60497.5 | +13.271 | false |
| fresh | graded_earned_d18 | desk_collect | 5 | 48/48 | 7.261 | 7.2778 | 1397.0 | 45540.0/53068.0 | -0.674 | false |
| fresh | graded_earned_d18 | desk_collect | 6 | 48/48 | 7.3102 | 7.3222 | 1405.0 | 45550.5/53364.0 | +0.000 | false |
| fresh | graded_earned_d18 | desk_sell | 4 | 48/48 | 8.2104 | 8.2271 | 1580.0 | 37008.0/60032.0 | +14.787 | false |
| fresh | graded_earned_d18 | desk_sell | 5 | 48/48 | 7.1483 | 7.1615 | 1378.0 | 45453.0/52335.0 | -0.061 | false |
| fresh | graded_earned_d18 | desk_sell | 6 | 48/48 | 7.1527 | 7.1724 | 1379.0 | 45485.5/52372.0 | +0.000 | false |
| fresh | graded_earned_d18 | touch_collect | 4 | 48/48 | 11.3036 | 11.3487 | 1888.0 | 36298.0/49076.0 | +4.375 | false |
| fresh | graded_earned_d18 | touch_collect | 5 | 48/48 | 10.7608 | 10.7896 | 1800.0 | 38638.5/46788.0 | -0.637 | false |
| fresh | graded_earned_d18 | touch_collect | 6 | 48/48 | 10.8298 | 10.8505 | 1811.0 | 38747.0/47070.5 | +0.000 | false |
| fresh | graded_earned_d18 | touch_sell | 4 | 48/48 | 11.1998 | 11.2354 | 1873.0 | 36212.5/48673.5 | +5.782 | false |
| fresh | graded_earned_d18 | touch_sell | 5 | 48/48 | 10.5871 | 10.6267 | 1774.0 | 38471.0/46114.5 | -0.004 | false |
| fresh | graded_earned_d18 | touch_sell | 6 | 48/48 | 10.5876 | 10.6326 | 1775.0 | 38480.0/46129.0 | +0.000 | false |
| fresh | existing | desk_collect | 5 | 0/48 | — | — | 8009.0 | 0.0/304347.0 | — | — |
| fresh | existing | desk_sell | 5 | 48/48 | 35.8793 | 35.8976 | 7454.0 | 0.0/283248.5 | +401.619 | false |
| fresh | existing | touch_collect | 5 | 0/48 | — | — | 7157.0 | 0.0/186071.0 | — | — |
| fresh | existing | touch_sell | 5 | 0/48 | — | — | 8645.0 | 0.0/224764.0 | — | — |

Full per-tier median case counts are in [summary.csv](summary.csv); individual trial rows are in [trials.jsonl](trials.jsonl).

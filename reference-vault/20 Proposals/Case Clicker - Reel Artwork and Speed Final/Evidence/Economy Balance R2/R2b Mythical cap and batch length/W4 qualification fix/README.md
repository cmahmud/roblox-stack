# Economy Balance R2b — W4 Qualification Fix

## Setup & Integrity
- Place copy: `/private/tmp/r2b_w4/place.rbxlx`
- Place SHA-256: `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` (verified)
- Item table SHA-256 (`candidate-item-economy.csv`): `0e96fde1c502890f516d492f85e0e3001f2f54d9e3c8e4486f02b89eeb699edc` (verified via `run_balance.prove_sources`)
- Local `Inputs` symlinked to `../../Inputs`; `run_balance.py` unmodified.
- Local `tune_balance.py` started from verified W1 copy and added `alt_discoveries: int = 0` plus levers `graded_earned_d18_q3`, `graded_earned_d18_q1`, `graded_earned_d18_q4or60`. Baseline `graded_earned_d18` behavior unchanged.
- Seed sets: `fresh_905` (`905000..905047`), `fresh_906` (`906000..906047`).

## Commands & Timings
```bash
W4="~/ROBLOX/Project Knowledge/20 Proposals/Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W4 qualification fix"
CC_BALANCE_PLACE=/private/tmp/r2b_w4/place.rbxlx python3 -B "$W4/run_w4.py" --repro
CC_BALANCE_PLACE=/private/tmp/r2b_w4/place.rbxlx python3 -B "$W4/run_w4.py" --run
```
- Reproduction check (`graded_earned_d18`, holdout `784100..784147`, 240 trials): **PASS 240/240** in `2.878s` ([reproduction_check.json](reproduction_check.json)).
- Full batch (312 tasks, 14,976 trials, 312 summary rows, 160 shortcut rows, `max_workers=3`): `16.57s` (`0.28 min`).

## Variant Comparison (Fresh Seed Sets `905000..905047` & `906000..906047`)

### Normal Profiles (default batch, `max_case=6`)

| Variant | Seed set | `desk_sell` p50 (h) | `desk_collect` p50 (h) | `touch_sell` p50 (h) | `touch_collect` p50 (h) | `desk_collect` qh (h) | `touch_collect` qh (h) | vs Q4 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Q4 | fresh_905 | 7.1527 | 7.3102 | 10.5876 | 10.8298 | 0.1867 | 0.2070 | +0.000% |
| Q3 | fresh_905 | 7.1527 | 7.3102 | 10.5876 | 10.8298 | 0.1867 | 0.2070 | +0.000% |
| Q1 | fresh_905 | 7.1527 | 7.3102 | 10.5876 | 10.8298 | 0.1867 | 0.2070 | +0.000% |
| Q4or60 | fresh_905 | 7.1527 | 7.3102 | 10.5876 | 10.8298 | 0.1867 | 0.2070 | +0.000% |
| Q4 | fresh_906 | 7.1542 | 7.3102 | 10.5894 | 10.8269 | 0.1804 | 0.2003 | +0.000% |
| Q3 | fresh_906 | 7.1542 | 7.3102 | 10.5894 | 10.8269 | 0.1804 | 0.2003 | +0.000% |
| Q1 | fresh_906 | 7.1542 | 7.3102 | 10.5894 | 10.8269 | 0.1804 | 0.2003 | +0.000% |
| Q4or60 | fresh_906 | 7.1542 | 7.3102 | 10.5894 | 10.8269 | 0.1804 | 0.2003 | +0.000% |

### Large-Batch Cliff (`click_batch >= 132`, `max_case=6`, `median_rarities = 3.0`)

| Variant | Policy | Batch | `fresh_905` q/r, p50 (h), qh (h) | `fresh_906` q/r, p50 (h), qh (h) |
|---|---|---:|---|---|
| Q4 | desk_collect | 132 | 0/48, 48/48, 30.1141, — | 0/48, 48/48, 30.1141, — |
| Q4 | desk_collect | 200 | 0/48, 48/48, 32.8346, — | 0/48, 48/48, 32.8346, — |
| Q4 | desk_collect | 400 | 0/48, 48/48, 40.6116, — | 0/48, 48/48, 40.6117, — |
| Q4 | touch_collect | 132 | 0/48, 0/48, —, — | 0/48, 0/48, —, — |
| Q4 | touch_collect | 200 | 0/48, 0/48, —, — | 0/48, 0/48, —, — |
| Q3 / Q1 | desk_collect | 132 | 48/48, 48/48, 13.8150, 0.4217 | 48/48, 48/48, 13.8151, 0.4217 |
| Q3 / Q1 | desk_collect | 200 | 48/48, 48/48, 18.7781, 0.6128 | 48/48, 48/48, 18.7781, 0.5926 |
| Q3 / Q1 | desk_collect | 400 | 48/48, 48/48, 30.6298, 1.1308 | 48/48, 48/48, 30.6298, 1.1308 |
| Q3 / Q1 | touch_collect | 132 | 48/48, 48/48, 23.1747, 0.6801 | 48/48, 48/48, 23.1747, 0.6801 |
| Q3 / Q1 | touch_collect | 200 | 48/48, 48/48, 32.1098, 1.0179 | 48/48, 48/48, 32.1100, 0.9841 |
| Q4or60 | desk_collect | 132 | 48/48, 48/48, 13.8190, 0.8949 | 48/48, 48/48, 13.8191, 0.8806 |
| Q4or60 | desk_collect | 200 | 48/48, 48/48, 18.7793, 1.2480 | 48/48, 48/48, 18.7793, 1.2480 |
| Q4or60 | desk_collect | 400 | 48/48, 48/48, 30.6300, 2.3060 | 48/48, 48/48, 30.6301, 2.3060 |
| Q4or60 | touch_collect | 132 | 48/48, 48/48, 23.1784, 1.4475 | 48/48, 48/48, 23.1783, 1.4242 |
| Q4or60 | touch_collect | 200 | 48/48, 48/48, 32.1112, 2.0852 | 48/48, 48/48, 32.1111, 2.0852 |

### Shortcut Audit (`shortcut_audit.csv`, 160 rows)
- Failures (`fails_1pct = true`): **0 / 160** (0 / 40 per variant across both seed sets).
- Fastest shortcut in every variant: `touch_collect_epic_or_lower` at `relative_time = 1.33599` (`fresh_905`) and `1.33672` (`fresh_906`).

Full data: [summary.csv](summary.csv), [shortcut_audit.csv](shortcut_audit.csv), [trials.jsonl](trials.jsonl).

# Offline Economy Simulation Report

**Research only · Experimental synthetic baseline · 13 December 2026**

This report documents offline Monte Carlo simulations conducted under the approved R1 baseline (`3f02f7d745f8`, [DEC-003](../10%20Decisions/DEC-003.md)–[DEC-008](../10%20Decisions/DEC-008.md), [DEC-011](../10%20Decisions/DEC-011.md), [DEC-014](../10%20Decisions/DEC-014.md)). **No prices, drop odds, rebirth thresholds, or profitability targets have been approved.**

- **Simulator:** [economy_sim.py](../../tools/economy_sim.py) (deterministic seeded Monte Carlo, synthetic accessory RAP values)
- **Full results table:** [ECONOMY_MODELS.csv](ECONOMY_MODELS.csv) (30 simulated scenarios, 60 seeds each)

## 1. Experimental baseline & preserved R1 rules

| Parameter | Value / Constraint | R1 Source |
|---|---|---|
| Starting Case-Bux | `10,000` | Experimental starting point |
| Starting click income | `10` Case-Bux / click | [DEC-005](../10%20Decisions/DEC-005.md) |
| First rebirth requirement | `1,000,000,000` (`1B`, provisional) | [DEC-007](../10%20Decisions/DEC-007.md), G01 |
| Quick-sell return | `100%` of RAP (`0%` fee) | [DEC-005](../10%20Decisions/DEC-005.md) |
| Marketplace fee | `1%` (marketplace only) | [DEC-005](../10%20Decisions/DEC-005.md) |
| Case lineup | 7 regular cases (`Common` → `Ultimate`) | [DEC-003](../10%20Decisions/DEC-003.md) |
| Rebirth reset & locks | Reset Case-Bux + unlocked RAP; keep locked items & unused Tix | [DEC-007](../10%20Decisions/DEC-007.md) |
| Multi-opening | Purchased with Tix; no fixed gameplay cap; no auto-open | [DEC-008](../10%20Decisions/DEC-008.md) |

## 2. Candidate economic models tested

Six models were evaluated across the 7 case tiers (`Common`, `Uncommon`, `Rare`, `Epic`, `Legendary`, `Mythical`, `Ultimate`):

| Model | Strategy | Price range (Common → Ultimate) | Nominal RTP range | StdDev (× price) |
|---|---|---|---|---|
| **M-A** | Deflationary Sink + Click-Driven | `250` → `100,000,000` | `80.0%` → `95.0%` | `2.63×` → `4.73×` |
| **M-B** | Balanced Variance Ladder | `250` → `40,000,000` | `92.0%` → `108.0%` | `3.02×` → `5.38×` |
| **M-C** | Accelerating +EV High-Variance | `500` → `500,000,000` | `102.0%` → `125.0%` | `3.35×` → `6.22×` |
| **M-D** | Bootstrap + Tapered +EV | `200` → `25,000,000` | `108.0%` → `103.0%` | `3.55×` → `5.13×` |
| **M-E** | Collector-Safe +EV & Click-Backed | `250` → `32,000,000` | `105.0%` → `114.0%` | `1.64×` → `2.81×` |
| **M-F** | True Collector-Positive +EV | `250` → `32,000,000` | `114.0%` → `120.0%` | `1.78×` → `2.96×` |

## 3. Baseline simulation results (3 rebirths, `exp_5x` = 1B → 5B → 25B, `100,000`-step cap, 60 seeds `1000–1059`)

### 3.1 Liquidator behavior (quicksell 100% of drops at 100% RAP)

| Model | Completion (3 RB) | RB1 median steps | RB2 delta | RB3 delta | Accelerating? | Median Tix | Median multi-open | Median stalls |
|---|---:|---:|---:|---:|---|---:|---:|---:|
| **M-A** | `0.0%` | — | — | — | No | `0` | `1` | `976.0` |
| **M-B** | `0.0%` | — | — | — | No | `0` | `1` | `704.0` |
| **M-C** | `0.0%` (`11.7%` RB1) | `89,377` | — | — | No | `0` | `1` | `504.0` |
| **M-D** | `0.0%` | — | — | — | No | `0` | `1` | `218.0` |
| **M-E** | **`100.0%`** | **`24,821.5`** | **`11,351.5`** | **`7,921.0`** | **Yes (`3.13×`)** | **`124`** | **`5`** | **`60.5`** |
| **M-F** | `100.0%` | `7,824.0` | `3,450.0` | `2,774.0` | Yes (`2.82×`) | `124` | `5` | `2.0` |

### 3.2 Collector behavior (lock all Mythical/Ultimate drops up to 20% of rebirth threshold)

At `0%` external RAP inflation, **0%** of pure-collector runs across M-A through M-F reached `1B` within `100,000` steps.

- **Cause ("The Collector Trap"):** Because `Mythical` and `Ultimate` drops carry `12%`–`38%` of total case EV, locking every top-tier drop reduces realized liquid Case-Bux RTP below `100%` on high-tier cases (`liquid_rtp_no_top2` = `0.60`–`0.96` on Epic–Ultimate).
- **With `+2%` RAP inflation per 10k steps (seeds `2000–2059`):** Both **M-E** (`100%` completion, `RB1 = 64,169.0`, `RB2 = 6,496.5`, `RB3 = 3,594.0`, `5.23B` locked RAP) and **M-F** (`100%` completion, `RB1 = 31,736.0`, `RB2 = 6,450.5`, `RB3 = 3,765.0`, `5.18B` locked RAP) completed all 3 rebirths with strong acceleration.

## 4. Sensitivity analysis on M-E (Liquidator, 60 seeds `2000–2059` per variant)

| Variant | Completion | RB1 median | RB2 delta | RB3 delta | Accelerating? | Median Tix | Multi-open |
|---|---:|---:|---:|---:|---|---:|---:|
| Baseline (`exp_5x`, `power_065`) | `100%` | `25,218.5` | `12,384.0` | `7,598.5` | Yes (`3.32×`) | `125` | `5.0` |
| Rebirth `poly_sq` (`1B·(r+1)²`) | `100%` | `25,218.5` | `12,384.0` | `6,386.0` | Yes (`3.95×`) | `82` | `5.0` |
| Rebirth `exp_10x` (`1B·10^r`) | `100%` | `25,218.5` | `12,933.5` | `11,808.0` | Yes (`2.14×`) | `259` | `6.0` |
| Tix `linear` (`10·ratio`) | `100%` | `25,218.5` | `10,815.5` | `6,264.5` | Yes (`4.03×`) | `324` | `6.0` |
| Tix `sqrt` (`10·√ratio`) | `100%` | `25,218.5` | `12,384.0` | `8,048.0` | Yes (`3.13×`) | `86` | `5.0` |
| Inflation `+2% / 10k steps` | `100%` | `15,528.0` | `5,066.0` | `3,520.5` | Yes (`4.41×`) | `125` | `5.0` |
| `Double Case-Bux` pass (`2×` click) | `100%` | `23,323.5` | `12,049.5` | `6,734.5` | Yes (`3.46×`) | `125` | `5.0` |

## 5. Key findings and recommendations

1. **Recommended primary candidate: Model M-E (`105%` → `114%` RTP, moderate `1.64×`–`2.81×` variance, `~6×–7×` price ladder)** paired with **`exp_5x` rebirth scaling** (`1B → 5B → 25B`) and **`power_065` or `sqrt` Tix rewards**.
   - Avoids the dead-end stalls of sub-100% sinks (**M-A**) and high-variance traps (**M-B**, **M-C**, **M-D**).
   - Avoids the overly fast `~7.8k`-step speedrun of **M-F** while preserving **3.1×–3.3× accelerating rebirth progression** via Tix multi-opening.
2. **100% RAP quicksell makes `Double Case-Bux` (click-only) modest mid/late-game:** In M-E, `Double Case-Bux` reduced RB1 median steps by `7.5%` (`25,218.5` → `23,323.5`) because case quicksell dominates once bankroll exceeds `~50,000`. Clarifying whether `Double Case-Bux` also applies to quicksell or only clicks is recommended before monetization design (see C02).
3. **Inflation & collector-mode guardrails:**
   - Under `+2%` RAP inflation per 10k steps, RB1 drops by `38.4%` (`25,218.5` → `15,528.0`) and RB3 delta drops by `53.7%` (`7,598.5` → `3,520.5`); `exp_5x` (or transitioning to `exp_10x` after Rebirth 3) is needed to absorb compounding wealth.
   - Pure collectors who lock every `Mythical`/`Ultimate` drop need higher mid/late-game click-upgrade scaling or selective locking (e.g., locking duplicates only after building a liquid bankroll).

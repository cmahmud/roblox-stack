# Offline Economy Simulation v2 — Long-Term, Multiplayer & Exact Tables

**Research only · Experimental synthetic baseline · 13 December 2026**

This report extends [ECONOMY_SIMULATION.md](ECONOMY_SIMULATION.md) using **M-E** as the primary candidate and **M-F** as the comparison baseline under R1 (`3f02f7d745f8`). **No prices, drop odds, rebirth thresholds, or upgrade costs have been approved.**

- **Simulator:** [economy_sim_v2.py](../../tools/economy_sim_v2.py) (30 seeds/scenario for single-player suites; 200-player × 20,000-tick multiplayer market simulation)
- **Dataset:** [ECONOMY_V2_RESULTS.csv](ECONOMY_V2_RESULTS.csv) (28 single-player scenarios across collector-trap, 20-rebirth, behavior, and shock suites)

---

## 1. Solving the Collector Trap (Preserving Unlimited Locks & 100% Quicksell)

Under [DEC-005](../10%20Decisions/DEC-005.md) (`100%` RAP quicksell) and [DEC-007](../10%20Decisions/DEC-007.md) (unlimited locks, locked value excluded from rebirth), locking every `Mythical` and `Ultimate` drop reduces liquid Case-Bux return below `100%` if `liquid_rtp_no_top2 < 1.00`. Three R1-compliant solutions were tested across 3 rebirths (`exp_5x` = `1B → 5B → 25B`, `100,000`-step cap):

| Scenario | Model | Behavior | 3-RB Completion | RB1 median steps | RB3 delta | Median locked RAP | Median stalls |
|---|---|---|---:|---:|---:|---:|---:|
| Baseline M-E Collector | `M-E` | `strict_collector` | `0.0%` | — | — | `2,811,172` | `1,245.5` |
| **S1:** M-E Liquid-Shifted | `M-E-S1` | `strict_collector` | `0.0%` | — | — | `4,646,524` | `179.0` |
| **S2:** M-E Click-Backed | `M-E-S2` | `strict_collector` | `0.0%` | — | — | `5,424,063` | `362.0` |
| **S3:** M-E Duplicate-Aware | `M-E` | `hybrid_dupe_lock` | **`100.0%`** | **`24,754.5`** | **`6,310.5`** | `24,642` | `71.0` |
| **S1:** M-F Collector-Positive | `M-F-S1` | `strict_collector` | **`100.0%`** | **`13,550.5`** | **`5,832.0`** | **`109,352,370,399`** | **`1.0`** |
| **S3:** M-F Duplicate-Aware | `M-F` | `hybrid_dupe_lock` | `100.0%` | `7,353.5` | `1,981.0` | `23,515` | `3.0` |

- **Why `M-E-S1` still stalled for `strict_collector` under `exp_5x`:** `M-E-S1` has `liquid_rtp_no_top2 = 0.9864` on `Common` and `0.9969` on `Uncommon` (and `1.0068–1.0163` on `Rare–Ultimate`). Early `Common`/`Uncommon` draws still bleed slightly when locking all top-2 drops.
- **Two complete solutions:**
  1. **Drop-table solution (`M-F-S1`, `liquid_rtp_no_top2 = 1.069–1.072` across all 7 tiers):** Even a `strict_collector` who locks 100% of `Mythical`/`Ultimate` drops completes 3 rebirths in `100%` of runs with `1.0` median stall and `109.35B` locked RAP.
  2. **Behavioral/UI solution (`S3`, `hybrid_dupe_lock`):** Keeping `M-E` (`105%–114%` RTP) while locking trophies only when bankroll ≥ `8×` case price (and quickselling duplicates) yields `100%` completion with `24,754.5` RB1 steps and `3.92×` RB3 acceleration.

---

## 2. Gameplay Time Conversion & 20-Rebirth Progression

Simulated steps are converted to active gameplay minutes using:
- **Clicking cadence:** `3.5` clicks/sec.
- **Case opening cadence:** `2.8s` per open batch (Standard Animation) vs. `0.55s` per open batch (`Skip Animation` pass, [DEC-011](../10%20Decisions/DEC-011.md)).

### 2.1 Long-term 20-rebirth results (`250,000`-step cap, `30` seeds `2000–2029`)

| Scenario | 20-RB Comp | RB1 steps | RB5 steps | RB10 steps | RB20 steps | RB1 min (Std / Skip) | RB20 min (Skip) | Multi-open | Value mult |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `M-E-S1` `poly_cube` (multi-open only) | `0.0%` | `11,789.0` | `31,161.5` | `74,783.5` | — | `549.0 / 107.9` | — | `51.0` | `1.00×` |
| **`M-E-S1` `poly_cube` + Expanded Tix** | **`100.0%`** | **`11,789.0`** | **`23,875.5`** | **`25,909.5`** | **`30,696.5`** | **`549.0 / 107.9`** | **`275.8`** | **`51.0`** | **`18.82×`** |
| `M-E-S1` `exp_2x` + Expanded Tix | `100.0%` | `11,789.0` | `24,120.5` | `26,322.0` | `66,105.0` | `549.0 / 107.9` | `600.2` | `63.0` | `43.54×` |
| `M-E-S1` `exp_2.5x` + Expanded Tix | `0.0%` | `11,789.0` | `24,075.0` | `28,507.0` | — | `549.0 / 107.9` | — | `79.0` | `115.80×` |
| `M-E-S1` `exp_5x` + Expanded Tix | `0.0%` | `11,789.0` | `26,693.5` | `129,160.5` | — | `549.0 / 107.9` | — | `69.0` | `66.21×` |
| `M-F-S1` `poly_cube` + Expanded Tix | `100.0%` | `4,434.0` | `10,644.0` | `12,567.5` | `17,113.0` | `205.9 / 40.5` | `151.3` | `51.0` | `18.82×` |

- **Key finding:** Multi-opening *alone* (`multi_only`) stalls between `RB10` and `RB20` because `Ultimate` case price (`32M`) is fixed while `RB20` (`rebirth_idx = 19`) under `poly_cube` (`1B · 20³`) requires `8.000T`. Enabling **expanded Tix upgrades after RB3** (e.g., a Tix-purchased value/luck multiplier, explicitly anticipated by [DEC-008](../10%20Decisions/DEC-008.md): *"Spend Tix initially on multi-opening only, expand later"*) achieves **100% RB20 completion** in `275.8` Skip-Animation minutes (`~4.60 hours`), with `RB10 → RB20` taking only `4,787` steps (`< 480 steps/rebirth`).
- **`exp_2.5x` and `exp_5x` fail at RB20:** At `rebirth_idx = 19`, `1B · 5¹⁹ = 1.91 × 10²²`, outpacing any bounded case-opening loop. **`poly_cube` (`1B · (r+1)³`)** or **`exp_2x` (`1B · 2^r`)** is required for 20+ rebirths.

---

## 3. Proportional vs. Nonlinear Tix Rewards (`M-E-S1`, `poly_cube`, 20 Rebirths)

| Formula | Definition | 20-RB Comp | RB1 steps | RB10 steps | RB20 steps | RB20 min (Skip) | Multi-open | Value mult |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `linear_global` | `⌊10 · W_sac / 1B⌋` | `100.0%` | `11,789.0` | `22,861.5` | `23,883.5` | `213.3` | `76.0` | `87.57×` |
| `linear_tier_prop` | `⌊10 · W_sac / R_r⌋` | `0.0%` | `11,789.0` | `165,666.0` | — | — | `11.0` | `1.32×` |
| **`power_065`** | **`⌊10 · (W_sac / 1B)^0.65⌋`** | **`100.0%`** | **`11,789.0`** | **`25,909.5`** | **`30,696.5`** | **`275.8`** | **`51.0`** | **`18.82×`** |
| `sqrt` | `⌊10 · √(W_sac / 1B)⌋` | `100.0%` | `11,789.0` | `30,637.0` | `41,681.5` | `376.5` | `41.0` | `9.36×` |
| `log` | `⌊10 · (1 + ln(W_sac / 1B))⌋` | `100.0%` | `11,789.0` | `37,862.5` | `75,857.5` | `689.7` | `27.0` | `4.05×` |

- `linear_tier_prop` gives only `10` Tix per rebirth at threshold, stalling around `RB10` (`multi_open = 11`).
- `linear_global` stays strictly proportional to `W_sac` (matching [DEC-007](../10%20Decisions/DEC-007.md) literally) but inflates `multi_open` to `76` and `value_mult` to `87.57×`; if strict linearity is retained, Tix upgrade costs should scale steeper (`~1.22×` per level instead of `1.12×`).
- `power_065` and `sqrt` are monotonic in sacrificed wealth and provide the cleanest long-term pacing (`41–51` multi-open by RB20).

---

## 4. Multiplayer Currency Circulation, Marketplace & Inflation (`200` Players, `20,000` Ticks)

Simulated `200` concurrent players (`80` liquidators, `60` hybrid traders, `30` strict collectors, `30` high-rollers) with `1.05×` RAP marketplace listings and the **1% marketplace-only fee** ([DEC-005](../10%20Decisions/DEC-005.md)):

| Metric (at tick `20,000`) | `M-E-S1` | `M-F-S1` |
|---|---:|---:|
| **Faucet — Clicks** | `1,405,440` | `37,120` |
| **Faucet — 100% RAP Quicksell** | `1,980.65T` (`1.981Q`) | `3,662.49T` (`3.662Q`) |
| **Sink — Case Purchases** | `1,466.19T` (`1.466Q`) | `2,572.33T` (`2.572Q`) |
| **Sink — Click Upgrades** | `264.36T` | `558.47T` |
| **Sink — Rebirth Resets** | `220.85T` | `434.39T` |
| **Sink — 1% Marketplace Fee** | **`276.57B`** (`27.66T` volume) | **`474.60B`** (`47.46T` volume) |
| **Circulating Case-Bux Supply** | `28.97T` | `96.83T` (`3.34×` higher) |
| **Total Locked RAP** | `37.32T` | `88.76T` |
| **Inflation Index** | **`1.2150×`** (`+21.5%`) | **`1.2305×`** (`+23.1%`) |
| **Items Unboxed (Common → Ultimate)** | `49.49M` total (`106,674` Ultimate) | `83.09M` total (`180,847` Ultimate) |
| **Top-Tier Items Locked** | `80,778` Mythical (`17.3%`), `18,356` Ultimate (`17.2%`) | `172,372` Mythical (`21.8%`), `39,353` Ultimate (`21.8%`) |

- **Stability finding:** Case purchases (`74.0%` of quicksell faucet), click upgrades (`13.3%`), rebirth resets (`11.1%`), and the `1%` marketplace fee keep `M-E-S1` circulating Case-Bux at `28.97T` (`3.34×` lower than `M-F-S1`) and stabilize the inflation index around `1.215×`.

---

## 5. Player Behaviors & RAP Price Shocks (`M-E-S1`, `poly_cube`, `10` Rebirths, `150,000`-step cap)

| Scenario | 10-RB Comp | RB1 steps | RB5 steps | RB10 steps | Locked RAP | Stalls |
|---|---:|---:|---:|---:|---:|---:|
| `beh_liquidator_none` (`4×` safety) | `100.0%` | `13,296.5` | `24,286.0` | `26,301.0` | `0` | `13.5` |
| `beh_high_roller_none` (`2×` safety) | `100.0%` | `10,100.0` | `21,253.5` | `23,301.0` | `0` | `36.0` |
| `beh_hybrid_dupe_none` (`8×` buffer lock) | `100.0%` | `13,461.0` | `25,786.5` | `27,837.5` | `6,950,561,609` | `15.5` |
| `beh_conservative_none` (`8×` safety) | `100.0%` | `18,387.5` | `35,157.5` | `37,193.0` | `0` | `10.0` |
| `beh_strict_collector_none` | `0.0%` | — | — | — | `20,655,740` | `189.0` |
| `shock_crash_30` (`-30%` at step 10k) | `0.0%` | `9,199.0` | — | — | `0` | `739.5` |
| `shock_crash_50` (`-50%` at step 10k) | `0.0%` | `9,199.0` | — | — | `0` | `1,317.0` |
| `shock_deflation_2pct` (`-2% / 10k`) | `3.3%` | `16,448.5` | `29,894` | `32,110` | `0` | `772.0` |
| `shock_spike_50` (`+50%` at step 10k) | `100.0%` | `10,289.5` | `12,071.0` | `13,362.5` | `0` | `2.5` |
| `shock_inflation_2pct` (`+2% / 10k`) | `100.0%` | `10,176.0` | `18,552.0` | `20,505.0` | `0` | `5.0` |
| `shock_cycle_20pct` (`±20%` sine) | `100.0%` | `3,025.0` | `6,621.5` | `8,674.0` | `0` | `0.5` |

- **Falling-price vulnerability:** A `-30%` or `-50%` RAP crash turns `105%–114%` RTP cases into `52%–80%` negative-EV sinks, halting `100%` of players before RB5. **Recommendation (C08):** Pair real RAP feeds with a dynamic case-price or off-sale RAP floor guardrail so sudden market drops do not break case EV.

---

## 6. Exact Proposed Specification (`M-E-S1` Primary Candidate)

### 6.1 Seven Regular Cases — Prices, RTP & Drop Probabilities

| Case Tier | Price | Total RTP | Liquid RTP (excl. Myth/Ult) | StdDev | Common | Uncommon | Rare | Epic | Legendary | Mythical | Ultimate |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **Common** | `250` | `105.0%` | `98.64%` | `1.11×` | `58.00%` (`0.6255×`) | `25.00%` (`0.9685×`) | `10.00%` (`1.5133×`) | `4.50%` (`2.7744×`) | `1.80%` (`5.8515×`) | `0.60%` (`7.5667×`) | `0.10%` (`18.1600×`) |
| **Uncommon** | `1,750` | `107.0%` | `99.69%` | `1.18×` | `57.20%` (`0.6221×`) | `25.00%` (`0.9633×`) | `10.32%` (`1.5051×`) | `4.74%` (`2.7594×`) | `1.96%` (`5.8197×`) | `0.66%` (`7.5255×`) | `0.12%` (`19.5664×`) |
| **Rare** | `12,000` | `109.0%` | `100.68%` | `1.26×` | `56.40%` (`0.6185×`) | `25.00%` (`0.9577×`) | `10.64%` (`1.4964×`) | `4.98%` (`2.7435×`) | `2.12%` (`5.7863×`) | `0.72%` (`7.4822×`) | `0.14%` (`20.9502×`) |
| **Epic** | `85,000` | `111.0%` | `101.63%` | `1.35×` | `55.60%` (`0.6148×`) | `25.00%` (`0.9519×`) | `10.96%` (`1.4874×`) | `5.22%` (`2.7269×`) | `2.28%` (`5.7512×`) | `0.78%` (`7.4370×`) | `0.16%` (`22.3109×`) |
| **Legendary** | `600,000` | `112.0%` | `101.63%` | `1.42×` | `54.80%` (`0.6055×`) | `25.00%` (`0.9375×`) | `11.28%` (`1.4649×`) | `5.46%` (`2.6857×`) | `2.44%` (`5.6643×`) | `0.84%` (`7.3245×`) | `0.18%` (`23.4385×`) |
| **Mythical** | `4,500,000` | `113.0%` | `101.60%` | `1.50×` | `54.00%` (`0.5963×`) | `25.00%` (`0.9234×`) | `11.60%` (`1.4427×`) | `5.70%` (`2.6450×`) | `2.60%` (`5.5786×`) | `0.90%` (`7.2137×`) | `0.20%` (`24.5265×`) |
| **Ultimate** | `32,000,000` | `114.0%` | `101.55%` | `1.58×` | `53.20%` (`0.5873×`) | `25.00%` (`0.9094×`) | `11.92%` (`1.4209×`) | `5.94%` (`2.6050×`) | `2.76%` (`5.4941×`) | `0.96%` (`7.1045×`) | `0.22%` (`25.5760×`) |

*(Note: For strict collector immunity even on `Common`/`Uncommon`, `M-F-S1` raises total RTP to `114%–120%` and `liquid_rtp_no_top2` to `106.9%–107.2%`, at the cost of `~2.7×` faster progression and `3.34×` higher circulating Case-Bux.)*

### 6.2 Click Upgrade Schedule (`cost = 100 · 2.10^L`, `income = 10 · 2.00^L`)

| Level | Cost (Case-Bux) | Income / Click | Payback (Clicks) |
|---:|---:|---:|---:|
| `0` | `100` | `10` | `10.0` |
| `5` | `4,084` | `320` | `12.8` |
| `10` | `166,799` | `10,240` | `16.3` |
| `15` | `6,812,232` | `327,680` | `20.8` |
| `20` | `278,218,429` | `10,485,760` | `26.5` |
| `25` | `11,362,721,659` | `335,544,320` | `33.9` |

### 6.3 Multi-Opening Tix Upgrade Schedule (`cost = round(5 · 1.12^(M-1))`)

| Multi-Open `M` | Next Upgrade Cost (Tix) | Cumulative Tix |
|---:|---:|---:|
| `1` | `5` | `0` |
| `2` | `6` | `5` |
| `5` | `8` | `24` |
| `10` | `14` | `74` |
| `15` | `24` | `162` |
| `20` | `43` | `316` |
| `30` | `134` | `1,072` |
| `40` | `415` | `3,420` |
| `50` | `1,290` | `10,710` |

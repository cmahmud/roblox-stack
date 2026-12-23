# Case Clicker — Economy Q3 Prototype Evidence

## What Changed
Only one file in the place was modified: the `Source` CDATA payload of `LocalScript` `TicketDeckV4` (`referent="RBXTD31160AEB3714594B8B95419981104F0"`) inside:
`Studio Test Build/Case Clicker - DISPOSABLE Q3 Bonus Prototype.rbxlx`

The backup in `Backups/Complete Saved Catalogue - source baseline.rbxlx` is untouched (SHA-256 `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31`).

New place SHA-256: `8b13c7934a354c3d647902247aa8f071d6460a65d0916b9d828e3c469afe0ed7` (rev 9; rev 8 backup `Backups/Q3 Prototype rev8 - before L3 luck and L4b styles.rbxlx` SHA-256 `2854ae6af4219b9a439c06d33992e21ddac8f41edce8e34406a3ecfd177615aa`)

### Rules Implemented (`graded_earned_d18_q3`)
Reference: `Case Clicker - Reel Artwork and Speed Final/Evidence/Economy Balance R2/R2b Mythical cap and batch length/W4 qualification fix/tune_balance.py`

1. **Qualification (Q3):** Latches once `discoveries >= 30` distinct accessory IDs (`sample.entry.id`) AND `rarities >= 3` distinct rarity groups (`sample.entry.rarity`) from accepted case openings in the current run.
2. **Qualifying-opening ordering:** Matches `tune_balance.py` lines 178–188:
   - Record discovery and rarity first.
   - Check and latch qualification.
   - Then credit charges if qualified and case tier is Epic+. Thus, the qualifying opening itself credits charges if it is Epic+.
3. **Case tier → charge mapping (1-based Luau index vs 0-based Python index):**
   - `1` Common (Python `0`): `+0`
   - `2` Uncommon (Python `1`): `+0`
   - `3` Rare (Python `2`): `+0`
   - `4` Epic (Python `3`): `+16`
   - `5` Legendary (Python `4`): `+28`
   - `6` Mythical (Python `5`): `+44`
   - `7` Ultimate (Python `6`): `+44`
   - Bank cap: `88` (clamped).
   - Quantity / Multi-Open is never multiplied into the credit.
4. **Boosted tap:**
   - Base click amount is taken verbatim from the existing expression `upgrade.model and upgrade.model:quote("click").value or 10` and passed into `q3TapOutcome(st, rank, active, base)` (never recomputed).
   - Bonus when `mode == "q3"` and `charges > 0` and `bonus > 0`: `floor(max(0, rank - 20)^2 / 18)`, consuming 1 charge per boosted tap and logging `charge_spend` (matches `tune_balance.py` line 229 `pay > flat`).
   - When `charges > 0` but `bonus == 0` (`rank <= 24`: `floor((24-20)^2 / 18) = floor(16/18) = 0`), the tap is ordinary (`boosted = false`, no charge used, no `charge_spend` log). Rank `25` is the first rank with `bonus > 0` (`floor(25/18) = 1`).
   - If `balance` is already at `MAX` (`add == 0`), the consumed charge is refunded.
   - When `charges == 0` or `mode == "baseline"`, tap behavior is unchanged.
5. **Rebirth reset:** `commitRebirth()` resets discoveries, rarities, qualification, and charges for the new run and logs a `rebirth` event.
6. **HUD:** Single compact `TextLabel` (`Q3Status`) positioned near `Wallet` inside `SafeCanvas` (`CoreUISafeInsets`).
   - Pre-qualification: `Discoveries X/30 · Rarities Y/3`
   - Post-qualification: `Boost C/88 · +B per click` (using `compact` formatter).
   - Hidden in `baseline` mode or when a modal/catalogue covers `Wallet`.
7. **Studio-only QA tools (`RunService:IsStudio()`):**
   - Compact `Q3QABar` with `QA: Q3`/`QA: BASE` toggle and `QA: JUMP` button, reflowed below `Q3Status` on narrow phone portrait so it does not overlap the wallet or status line.
   - `BindableFunction` named `Q3QA` under `script.Parent` (`PlayerScripts`) supporting `"mode"` (`"baseline"` | `"q3"`), `"jump"` (rank 300, speed 50, qualified=true, charges=0, cash=500,000), `"dump"` (returns ring-buffer log, max 2,000 entries, `os.clock` timestamps), and `"state"` (`{mode, qualified, discoveries, rarities, charges, rank, bonus, cash}`).
   - Ring-buffer events (each tagged with `mode`): `tap`, `open_start`, `open_end`, `blocked_reopen`, `cash_stall`, `upgrade`, `charge_credit`, `charge_spend`, `qualification`, `mode_change`, `rebirth`, `qa_jump`. Prints nothing unless dumped.
   - **Baseline isolation (P1 & P2 fixes):** When `mode == "baseline"`, `q3RecordOpening` returns immediately with no discovery/rarity recording, no qualification, and no charge credit, and `nextSample()` skips the Q3 hook altogether. `q3ApplyJumpState(st)` only sets `qualified=true` and `charges=0` when `mode == "q3"`; in baseline, `qa_jump` sets rank 300, speed 50, and cash 500,000 only and logs the actual unchanged `qualified`/`charges`. Existing Q3 state stays frozen while in baseline (not reset on mode switch); `open_start`/`open_end` and other telemetry logs still record tagged with `mode = "baseline"`.
8. **Spin-lock (no exiting non-instant Opening) & paired `open_start`/`open_end` logging:**
   - While `surface.active and state == "Opening" and not instant`, all exit paths are blocked: `CloseCases` X (`dismiss.Visible`/`dismiss.Active` false at creation L4134–4136 and in `apply(f)` L4174–4176), `close()` (L4559), `surface.back()` (L4564), deck navigation / `Escape` fallback in `change(i)` (L951–952), and keyboard/gamepad `Escape`/`ButtonB` bindings in `UIS.InputBegan` (L1242–1245).
   - Defence in depth: `q3OpenLockEnd` records `os.clock() + q3OpenDur` when a non-instant opening starts (L4526), caps via `math.min` if Reduced Motion shortens it (L4540), and clears on `complete()` (L4549). Both `start()` (L4491) and `nextSample()` (L3765) refuse to start before `q3OpenLockEnd` unless `instant == true` (no debit, no draw, logs `blocked_reopen`).
   - Paired logging: `q3BeginOpenLog` / `q3EndOpenLog` attach a monotonic `openId` to `open_start`/`open_end` and guarantee at most one `open_end` per `open_start`. Interruptions (`halt()` L3136, receipt replace in `nextSample()` L3776, `commitRebirth()` L7614, `q3SetMode()` L9101, `q3JumpLateSnapshot()` L9118) log `why="interrupted"` with elapsed reel seconds.
9. **Unchanged:** 10,000 starting Case-Bux, 1B rebirth threshold, 8 s → 3 s opening times, Reduced Motion, item values, case prices, odds/weights, lock rules, sale logic, and existing UI layout. No persistence, DataStore, AnalyticsService, network calls, or RemoteEvents added.

## Luck L1 (Case Luck Upgrade)
- **Catalog (`id="luck"`):** `price=1250`, `step=1250`, `base=0`, `gain=1`, `limit=12` (levels 1–12 cost `1,250..15,000`, total `97,500`), description `"Slightly favors rarer finds."` (no odds stated). Purchasable (`reason` no longer `"unavailable"` for `luck`; `slots` stays `"unavailable"`).
- **Rebirth reset:** `luck` is a standard upgrade (`permanent=false`), so `upgrade.model:resetStandard()` resets it to level `0` on Rebirth.
- **Draw formula (`Stack.roll`, formula A from `Luck L1 Proposal/Evidence/run_balance.py`):**
  - At `k == 0`: executes the exact original `OfficialRegistry.atTicket(case, rng:NextInteger(1, OfficialRegistry.total(case)))` path (identical RNG consumption).
  - At `k > 0`: tilts non-zero rarity weights `w_i' = w_i * (1 + k/100)^(i - lo)` (where `lo` is the lowest non-zero rarity index), normalises, samples rarity with `rng:NextNumber()`, then samples uniformly within `OfficialRegistry.tiers[rarity]`.
  - Multi-Open still rolls exactly **one** item per opening and multiplies its stack count.
- **RTP cross-check (`rtp_by_level.csv`, formula A, param `0.01`, `k=0` & `k=12`):** All 7 cases matched to `0.00e+00` in Python (`Fraction`) and `< 1e-9` in Luau headless tests.

## Hidden Odds & Case Contents
Removed or disabled every pre-open view of case contents or probabilities (players learn drops by opening):
- `caseArt.strip` (`PossibleRewards` strip): disabled in definition (L2965) and removed calls in `renderSelection` (was L3523), `positionQuantity` (was L3617), and `Opening` cold-start hinge stage (was L4129). `caseArt.takeSamples` remains active for the spinning reel itself.
- `displayOdds` (was L3365–3380): removed rarity names, item counts, and `%` labels.
- `Odds` toggle button in `drawDecision` (was L3506–3509): removed and drawer widened to fill cleanly with no dead gap.
- `ShowCasePreview` / `showArt` toggle in `renderSelection` (was L3576–3579, L3591–3592): removed; tabbed header widened cleanly (`rightEdge = w - 51`).
- `oddsOpen` header/branches in `renderSelection`: removed (`oddsOpen=false; showArt=false`).
- Upgrades `luck` description: changed from `"Better odds for rare finds."` to `"Slightly favors rarer finds."`.
- Kept: case name, case 3D art/model (`exhibit`), price, quantity picker, spinning reel, reward window, and owned inventory.

## L2 Values and Luck 100
- **Item values (`CCOfficialCopyData01..08`):** Updated all `1,949` items by `assetId` to `round(0.01 * Roblox RAP)` from `Case Clicker - Luck L1 Proposal/Evidence/L2 Luck100 and RAP values/rap_values_by_item.csv` (`scale=0.01`). Tiers unchanged.
  - Shard rows changed: Data01..07 (`255/255` each), Data08 (`164/164`).
  - Tier min/max (`unitValue`): T1 `1–11` (278), T2 `11–25` (278), T3 `25–43` (279), T4 `43–78` (278), T5 `78–175` (279), T6 `175–650` (278), T7 `655–280,597` (279).
- **Case prices (`CCOfficialCopyCaseConfig`):** Common `25→8`, Uncommon `75→17`, Rare `150→34`, Epic `350→61`, Legendary `750→125`, Mythical `1500→825`, Ultimate `3500→6489`. `rarityWeights` unchanged. `TicketDeckV4` loads `costs` directly from `OfficialRegistry.cfg`.
- **Luck 0..100 (`TicketDeckV4`, `rev7→rev8` diff: `Evidence/TicketDeckV4.rev7-to-rev8.diff`, 38 lines):**
  - Catalog `id="luck"`: `price=500`, `step=0`, `growth=1.06`, `base=0`, `gain=1`, `limit=100` (display `"+k% luck"`).
  - `Model:quote`: geometric cost `math.floor(item.price * (item.growth ^ purchases) + 0.5)` when `item.growth` is set (`500, 530, 562, …, 160,048`; total `2,819,181`). Other upgrades unchanged.
  - `luckTiltWeights`: `w_i' = w_i * (1 + 0.0012 * k)^(i - lo)` (at `k=100`, identical to old `0.01` tilt at `k=12`). `k=0` stays bit-for-bit the original `atTicket` draw. Resets at Rebirth; Multi-Open still rolls one item.
- **In-place RTP (`k=0` vs `k=100`, all `csv diff = 0.00e+00`, all `RTP100 <= 96%`):**
  - Case 1 (`8`): `82.7967%` → `85.0706%`
  - Case 2 (`17`): `89.2295%` → `91.4775%`
  - Case 3 (`34`): `89.7601%` → `91.3056%`
  - Case 4 (`61`): `89.4031%` → `90.9676%`
  - Case 5 (`125`): `89.7657%` → `92.0808%`
  - Case 6 Mythical (`825`): `87.6583%` → `95.8991%`
  - Case 7 Ultimate (`6489`): `89.9943%` → `94.4539%`
- **Value-dependent code reported (unchanged):**
  - `ClassicStyle` body-part style thresholds (`{min=0..250_000}`): `TicketDeckV4.q3.luau` L1335–1359, applied at L1401–1408 (`InventoryRAP`).
  - Overhead `VALUE` label formatting: L1455 (`compact(sf:GetAttribute("InventoryRAP") or 0).." VALUE"`).
  - Auto-Sell threshold parsing & allowlist: L226–310.
  - Rebirth minimum threshold (`1,000,000,000` Case-Bux + unlocked RAP): unchanged.
  - Q3 boosted-click bonus (`floor(max(0, rank-20)^2/18)`): independent of item values.

## Verification Results
- **`luau-lsp analyze --platform=standard`:** original `529`, Q3 `538` (`Enum -2`, `Instance +5`, `UDim +5`, `script +1` — Roblox globals only; **0** new non-Roblox unknown globals).
- **Compile check (`rbx-headless 0.6.1 --check`):** `Compiled 65 scripts`, `passed: true`, `failed: 0` (`elapsed_ms: 1670`).
- **Seeded headless rule test (`q3_rule_test.luau`):** `passed: 1`, `failed: 0` (`elapsed_ms: 13`) — covers all Q3 rules, rank 24/25/26 spend, reopen lock, `open_start`/`open_end` pairing, baseline freeze, `q3ApplyJumpState`, `q3UpgradeLogPayload`, L2 in-place RTP (`k=0` & `k=100`, all `<= 96%`, `k=100@0.0012 == k=12@0.01`), `k=0` identical RNG draw, geometric luck pricing (`500, 530, 562, …, 160,048`, total `2,819,181`), limit `100`, rebirth reset.
- **Known failing control:** `passed: 0`, `failed: 1` (expected wrong bonus `4356`, got `4355`).
- **XML structural diff proof (`rev7 → rev8`):** 21,857 items, 65 scripts, **10** scripts changed: `TicketDeckV4`, `CCOfficialCopyCaseConfig`, and `CCOfficialCopyData01..08` only.

## Limits
- Offline XML/Luau edit and headless verification only. **No Roblox Studio rendering, touch/safe-area visual inspection, live `Q3QA` invocation, or audible verification of rev8 has been performed yet.**

## Rev 9 — L3 Luck Curve & L4b Character Style Thresholds (2026-12-19)
- **Luck upgrade cost curve (`TicketDeckV4`, `Evidence/TicketDeckV4.rev8-to-rev9.diff`):**
  - Catalog `id="luck"`: changed `growth=1.06` → `growth=1.1416` (`price=500`, `limit=100` unchanged).
  - Formula unchanged: `math.floor(item.price * (item.growth ^ purchases) + 0.5)`.
  - Costs: level 0 → `500`, level 1 → `571`, level 2 → `652`, level 99 → `247,088,228`; sum over `0..99` = `1,992,058,058`.
  - `luckTiltWeights` (`0.0012` per level) and Rebirth reset unchanged (only `multi` has `permanent=true`).
- **Character style thresholds (`ClassicStyle.bands`, lines 1338–1359):**
  - Updated the 21 nonzero `min` values only; all `key`, `material`, `rgb`, and band-selection logic unchanged; strictly increasing:
    `0, 35, 110, 160, 260, 340, 510, 680, 860, 1_100, 1_300, 1_400, 1_900, 2_400, 4_400, 6_500, 9_300, 11_000, 18_000, 30_000, 72_000, 350_000`.
- **Rev 9 verification results:**
  - Place SHA-256: `8b13c7934a354c3d647902247aa8f071d6460a65d0916b9d828e3c469afe0ed7`.
  - Byte-identity outside `TicketDeckV4` `Source` CDATA: verified (`21,857` items, `65` scripts, `1` script changed: `RBXTD31160AEB3714594B8B95419981104F0`).
  - `rbx-headless 0.6.1 --check`: `Compiled 65 scripts`, `passed: true`, `failed: 0` (`elapsed_ms: 1677`).
  - `Evidence/q3_rule_test.luau`: `passed: 1`, `failed: 0` (`elapsed_ms: 23`); failing control (`4356` vs `4355`): `passed: 0`, `failed: 1` (`elapsed_ms: 11`). Note: `q3_rule_test.luau` retains its self-contained rev 8 luck pricing check (`2,819,181`).
  - `Evidence/rev9_luck_style_test.luau`: `passed: 1`, `failed: 0` (`elapsed_ms: 13`) — asserts `500 / 571 / 652`, sum `1,992,058,058`, strictly increasing `min`s, `choose(34) = Classic`, `choose(35) = Harbor blue wool`, `choose(349_999) = Aurora neon`, `choose(350_000) = Pearl neon`, `luck` not permanent, and old `growth=1.06` failing control rejected (`2,819,181 ~= 1,992,058,058`).
  - `luau-lsp analyze --platform=standard`: `538` unknown globals (unchanged from rev 8).
- **Limits:** Offline XML/Luau edit and headless verification only. No Roblox Studio rendering, touch/safe-area visual inspection, live `Q3QA` invocation, or audible verification of rev 9 has been performed.

## Rev 10 — L6b Per-Tier Values, Original Case Prices, Divine Rename, 1.93× Click & Style Thresholds (2026-12-19)
- **Approved inputs (read-only):** `Case Clicker - Luck L1 Proposal/Evidence/L5 Rolimons RAP refresh/L6b Per-tier values/`.
- **Item values (`CCOfficialCopyData01..08`):** updated field 5 (`unitValue`) for all **1,949 / 1,949** items matched by `assetId` (0 unmatched). See `Evidence/data_modules_rev9_to_rev10.md`.
- **Case prices (`CCOfficialCopyCaseConfig`):** Common `2,500`, Uncommon `5,000`, Rare `17,500`, Epic `50,000`, Legendary `125,000`, Mythical `250,000`, Divine `1,000,000`. Weights and total (`7756200`) unchanged.
- **Case 7 rename (`TicketDeckV4`, `Evidence/TicketDeckV4.rev9-to-rev10.diff`):** renamed `"Ultimate"` → `"Divine"` in comment L626, `names`, `profiles` key, `order`, `ownNames`, and Auto-Sell `tiers`. Official Roblox item names in data/catalogue modules left untouched.
- **Click income (`TicketDeckV4`):** tap pays `math.floor((base + bonus) * 1.93 + 0.5)` where `base = upgrade.model:quote("click").value` (`10 + 5*rank`) and `bonus = floor(max(0, rank - 20)^2 / 18)` when Q3 is active. Charge consumption unchanged (1 charge spent only when raw `bonus > 0`).
  - `display("click", ...)` shows multiplied payout (`19 / click` → `29 / click` at rank 0); upgrade costs unchanged (`price=500, step=500`).
  - HUD `"+%s per click"` line shows actual extra Case-Bux (`q3ClickTotal(base, bonus) - q3ClickTotal(base, 0)`).
  - QA log `tap` entry reports truthful `base`, `bonus`, `total` (`base + bonus == total == amount`).
- **Character style thresholds (`ClassicStyle.bands`):** updated all 22 `min` values (keeping keys, materials, RGB): `0, 180, 550, 2_400, 3_400, 9_800, 16_000, 23_000, 33_000, 44_000, 55_000, 63_000, 80_000, 100_000, 130_000, 170_000, 220_000, 260_000, 360_000, 460_000, 610_000, 1_100_000`.
- **Rev 10 verification results:**
  - Place SHA-256: `aaaada5734df0f1e3a436a8621a3f8747bb5f2237710258875cbeabb819de329` (backup rev 9: `8b13c7934a354c3d647902247aa8f071d6460a65d0916b9d828e3c469afe0ed7`).
  - **Diff scope:** byte-for-byte identical outside the 10 target script CDATA blocks (`TicketDeckV4`, `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01..08`).
  - **Values:** 1,949/1,949 in-place values equal L6b `unitValue`.
  - **RTP (in-place using `pct` weights vs L6b `case_prices.csv`):** Δ ≤ `1.11e-16` across all 7 cases; base ≈ 90.00%, max (`k=100`) between 91.72% and 93.83% (all ≤ 96%).
  - **Compile (`rbx-headless 0.6.1`):** `65/65` scripts compiled cleanly.
  - **Tests (`rbx-headless 0.6.1 --empty --jobs 2`):** `q3_rule_test.luau`, `rev9_luck_style_test.luau`, and `rev10_prices_click_test.luau` all passed (3/3), including all known failing controls rejected.
  - **Lint (`luau-lsp analyze`):** `538` unknown globals (unchanged from rev 9).
- **Limits:** Offline XML/Luau edit and headless verification only. No Roblox Studio rendering, touch/safe-area visual inspection, live `Q3QA` invocation, or audible verification of rev 10 has been performed.


## Rev 10.1 — HUD Boost Display Fix (2026-12-19)
- **Backup verified:** `Backups/Q3 Prototype rev10 - before HUD fix.rbxlx` (`aaaada5734df0f1e3a436a8621a3f8747bb5f2237710258875cbeabb819de329`). Untouched.
- **New place SHA-256:** `942abcc056872def37bcf354d1c88ecad18ee5ff21a0cb41d2696563760d5882`
- **Change:** One-line fix in `q3FormatHudText` inside `LocalScript` `TicketDeckV4` (`referent="RBXTD31160AEB3714594B8B95419981104F0"`), mirrored in `Evidence/TicketDeckV4.q3.luau`. When `q3State.charges <= 0`, `extra` is `0`, so the HUD reads `Boost 0/88 · +0 per click`. Diff: `Evidence/TicketDeckV4.rev10-to-rev10.1.diff`.
- **Verification:**
  - Byte-identical to rev 10 backup outside `TicketDeckV4` `Source` CDATA (+31 bytes inside `Source`).
  - `rbx-headless 0.6.1 --check`: `PASS <check>` — `Compiled 65 scripts`.
  - `q3_rule_test.luau`, `rev9_luck_style_test.luau`, `rev10_prices_click_test.luau`: `3/3 passed` with all failing controls rejected, including the new rev 10.1 HUD `charges = 0` (`+0`) and `charges = 12` at rank 300 (`+8,405`) assertions and failing control.


## Rev 11 — L7 Scenario S4: Profitable Cases, Tilt 0.013 & Style Thresholds (2026-12-19)
- **Approved inputs (read-only):** `Case Clicker - Luck L1 Proposal/Evidence/L5 Rolimons RAP refresh/L7 Profitable cases/` (`README.md`, `scenarios.csv`, `thresholds.csv`, `sim.py`).
- **Backup verified:** `Backups/Q3 Prototype rev10.1 - before L7 profitable cases.rbxlx` (`942abcc056872def37bcf354d1c88ecad18ee5ff21a0cb41d2696563760d5882`). Untouched.
- **New place SHA-256:** `50e0840118776c482a9dc57c171a6a75805adc0e8d43ce5725817e89acef0047`.
- **Item values (`CCOfficialCopyData01..08`):** updated field 5 (`unitValue`) for all **1,949 / 1,949** items using `max(1, round(Fraction(rev10_1_unitValue * 138, 90)))` (round-half-even matching `sim.py`). Minimum new value: `561` (0 clamped). See `Evidence/data_modules_rev10.1_to_rev11.md`.
- **Luck tilt (`TicketDeckV4`):** changed `luckTiltWeights` per-level tilt from `0.0012` (`0.12%`) to `0.013` (`1.3%`) and updated its comment (lines 667 and 678). Level-0 draw path, pricing (`round(500 * 1.1416^k)`), limit `100`, and rebirth reset unchanged. Diff: `Evidence/TicketDeckV4.rev10.1-to-rev11.diff`.
- **Character style thresholds (`ClassicStyle.bands`):** updated all 22 `min` values (keeping keys, materials, RGB): `0, 280, 840, 3_600, 5_200, 15_000, 25_000, 36_000, 50_000, 67_000, 84_000, 97_000, 130_000, 160_000, 210_000, 260_000, 360_000, 420_000, 570_000, 800_000, 1_000_000, 1_800_000`.
- **Rev 11 verification results:**
  - **Diff scope:** byte-for-byte identical to rev 10.1 outside the 9 target script `Source` blocks (`TicketDeckV4`, `CCOfficialCopyData01..08`).
  - **Values:** 1,949/1,949 verified against `round_half_even(L6b * 138 / 90)`.
  - **RTP (in-place, tilt `0.013`):** matches `L7/scenarios.csv` S4 — base `137.9987%–138.0000%`, max (`k=100`) `155.7698%–194.5971%`.
  - **Compile (`rbx-headless 0.6.1 --check`):** `PASS <check>` — `Compiled 65 scripts`.
  - **Tests (`rbx-headless 0.6.1 --empty --jobs 2`):** `4/4 passed` (`q3_rule_test.luau`, `rev9_luck_style_test.luau`, `rev10_prices_click_test.luau`, `rev11_profit_test.luau`) with all failing controls rejected.
  - **Lint (`luau-lsp analyze --platform=standard`):** `538` unknown globals (unchanged from rev 10.1).
- **Limits:** Offline XML/Luau edit and headless verification only. No Roblox Studio rendering, touch/safe-area visual inspection, live `Q3QA` invocation, or audible verification of rev 11 has been performed.


## Rev 11.1 — QA JUMP cash raised to 10,000,000 (2026-12-19)
- **Backup verified:** `Backups/Q3 Prototype rev11 - before QA cash.rbxlx` (`50e0840118776c482a9dc57c171a6a75805adc0e8d43ce5725817e89acef0047`). Untouched.
- **New place SHA-256:** `19981699a2334d9edb231b9cbe8ad03c94b4417fd6e0d639893a3548b70d8b92`.
- **Change (`TicketDeckV4`, referent `RBXTD31160AEB3714594B8B95419981104F0`):** in `q3JumpLateSnapshot` (line 9145), changed `balance = 500000` to `balance = 10000000` (10 Divine cases at 1,000,000). `q3Log("qa_jump", ...)` already reads `cash = balance` dynamically. Rank 300, speed 50, q3-only qualified/charges behavior, and baseline isolation are unchanged. Diff: `Evidence/TicketDeckV4.rev11-to-rev11.1.diff`.
- **Rev 11.1 verification results:**
  - **Diff scope:** 1 line changed in `TicketDeckV4` only; byte-identical to rev 11 backup outside `TicketDeckV4` `Source` CDATA.
  - **Compile (`rbx-headless 0.6.1 --check`):** `PASS <check>` — `Compiled 65 scripts`.
  - **Tests (`rbx-headless 0.6.1 --empty --jobs 2`):** `4/4 passed` (`q3_rule_test.luau`, `rev9_luck_style_test.luau`, `rev10_prices_click_test.luau`, `rev11_profit_test.luau`) with all failing controls rejected.
- **Limits:** Offline XML/Luau edit and headless verification only. No Roblox Studio launch or live `Q3QA` invocation performed.

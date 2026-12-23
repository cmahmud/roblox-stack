---
tags: [case-clicker, economy, prototype, q3]
status: disposable prototype rev 7 (Q3 + Luck L1 + hidden odds), reviewed, awaiting owner playtest
date: 2026-12-19
---

# Case Clicker: Economy Q3 Prototype (disposable)

This is a local, unpublished playtest copy of the Complete Saved Catalogue build. It tests the R2b Q3 boosted-click rule ([[Economy Balance R2 - First Rebirth]], follow-up "Q3 qualification fix"). It is not an approved economy change. Prices, odds, item values, the 10K start, the 1B rebirth, 8→3 s openings and lock rules are unchanged.

## Files
| File | SHA-256 |
| --- | --- |
| Source (unchanged): `Case Clicker - Complete Saved Catalogue/Studio Test Build/…Studio Preserved.rbxlx` | `7ed090bf64a3ac18cbf317d6c56cb5884ea5054942f735f15b42c24fe79c0c31` |
| `Backups/Complete Saved Catalogue - source baseline.rbxlx` | `7ed090bf…` (byte-identical) |
| `Studio Test Build/Case Clicker - DISPOSABLE Q3 Bonus Prototype.rbxlx` | `6b8c0a151f501b557ee72c07fdccf0ecc1ecf769fb012bbe1f137a09cae1206d` (rev 7; earlier: rev 6 `4d95e34b…`, rev 5 `afe87b81…` (backup `Backups/Q3 Prototype rev5 - before Luck L1.rbxlx`), rev 4 `6c099eed…`, rev 3 `bd734586…`, rev 2 `85f80276…`) |
| `Evidence/TicketDeckV4.original.luau` / `.q3.luau` / `.diff` | see `Evidence/SHA256SUMS.txt` |

Only the `TicketDeckV4` LocalScript changed: 1 of 21,857 items, with 65 scripts in both versions.

## Rule as built (reference: W4 `tune_balance.py`, variant `graded_earned_d18_q3`)
- **Qualification:** 30 distinct discoveries spanning ≥3 rarity groups in the current run. Once met, it stays on for the run. Discoveries are recorded when an opening is paid and committed, before the reel plays.
- **Charges:** after qualification, each accepted opening credits Epic +16, Legendary +28, Mythical +44, Ultimate +44, and lower cases 0. The bank caps at 88 and the credit is never multiplied by Multi-Open quantity. If an opening is the one that qualifies the player, it earns charges itself (same order as the simulator).
- **Boosted tap:** pays the existing click amount (`upgrade.model:quote("click").value`) plus floor((rank−20)²/18), and consumes one charge **only when that bonus is > 0** (rank ≥ 25, matching the simulator's `pay>flat`). Ordinary Click Power is unchanged.
- **Rebirth:** discoveries, qualification and charges reset with the run.
- **HUD:** one line under the wallet: `Discoveries X/30 · Rarities Y/3`, then `Boost C/88 · +B per click`.
- **Studio-only QA:** `QA: Q3`/`QA: BASE` switch and `QA: JUMP` (rank 300, max speed, qualified, 0 charges, 500,000 cash). A `PlayerScripts.Q3QA` BindableFunction offers `mode`, `jump`, `dump`, `state`. A 2,000-entry in-memory event log records taps, open start/end, cash stalls, upgrades, charge credit/spend, qualification, mode changes and rebirth. No persistence, no AnalyticsService, no network.

## Verification
**Offline (Helium, Gemini medium):**
- rbx-headless 0.6.1 compiled all 65 scripts.
- A seeded rule test passed: qualification 29/3 ✗, 30/2 ✗, 30/3 ✓; credits 0/0/0/16/28/44/44; ×1 and ×10 give the same credit; cap 88; bonus is 0 at rank 24, 1 at 25, 2 at 26 and 4,355 at 300; one charge per boosted tap; rebirth reset.
- A known failing control fails.
- The results cross-check against the Python reference.
- A structural XML diff shows only TicketDeckV4 changed.
- `luau-lsp analyze` shows no new non-Roblox unknown globals compared with the original.

**Official Studio (Play, one instance, never saved):**
- *Rev 1 (`e1f40e9f…`)* failed: `QA: JUMP`, and therefore any post-qualification HUD refresh, called the number formatter before it was declared (`attempt to call a nil value`). headless compile cannot catch this. It was fixed in `85f80276…`.
- *Rev 2, desktop:*
  - The HUD showed `Discoveries 0/30 · Rarities 0/3` at start.
  - The jump produced rank 300, qualified, and `Boost 0/88 · +4,355 per click`.
  - An ordinary click with 0 charges paid 1,510.
  - A real Mythical opening through the UI (×1) credited +44 and logged `charge_credit` → `open_start` → `open_end` (3 s reel, Reduced Motion off).
  - Boosted clicks paid 5,865 each and spent one charge each (44→42).
  - Ultimate openings credited +44 and then +21, clamping at 88.
  - Baseline mode hid the HUD and a click paid 1,510 with 88 charges left untouched.
- *Rev 2, iPhone 17 Pro emulator:* in both portrait (401×778) and landscape (750×381), the HUD line and QA bar sit under the wallet without overlapping it or the deck. Captures are in `Evidence/Studio/`. The device simulator was stopped afterwards.
- Note: the owner interacted with the session part-way through, so some log entries (≈20 taps, extra Ultimate openings) are manual, not scripted.

## Rev 3: spin lock and log pairing (owner request, 2026-12-19)
- **Spin lock:** without the Skip Animation entitlement, a running opening cannot be exited. The CloseCases X is hidden and inert. `close()`, `surface.back()`, deck navigation (`change`), Escape and ButtonB all do nothing mid-spin.
- **Backup guard:** a reopen lock (`os.clock()` + actual reel duration, shortened when Reduced Motion applies) refuses any new opening, including Open Again and the quantity picker, before the previous reel's end. There is no debit or draw, and a `blocked_reopen` event is logged. The lock is not cleared by hiding the surface. Skip owners (instant) are unaffected.
- **Log pairing:** `open_start`/`open_end` share an `openId`. Any ending other than natural completion logs one `open_end` with `why="interrupted"` and the elapsed seconds; there are never duplicates.
- **Studio (rev 3, desktop):** mid-spin, the X was hidden and Escape, ButtonB, Inventory and Cases had no effect. A natural spin logged one `open_end` ("natural", 8 s). A QA jump mid-spin logged "interrupted" (1.98 s), and the reel then finished with no second `open_end`. The backup reopen lock is covered by the headless pure-function test only, because no UI path can hide the surface mid-spin any more.
- Note: the QA jump marks the opening "interrupted" even though its reel keeps playing visually. This only affects the QA tool.

## Independent review (Codex `codex_2`, Astra low; the implementer was Helium)
- **Round 1 (rev 3): FAIL.** P1: openings in baseline mode still recorded discoveries and credited charges, which became spendable after switching back to Q3. Fixed in rev 4: Q3 recording returns early outside q3 mode, Q3 state is frozen (not reset) across mode switches, and every log entry is tagged with the mode. Studio: jump → baseline → Mythical opening left charges at 0 and discoveries at 0.
- **Round 2 (rev 4): FAIL.** It confirmed the P1 fix and found P2: QA Jump in baseline set qualified = true and charges = 0. Fixed in rev 5 with the pure helper `q3ApplyJumpState`, which only applies in q3 mode. Studio check (not re-reviewed, because the two-round limit was reached): baseline → Jump → Q3 showed qualified = false and the HUD read "Discoveries 0/30"; Jump in Q3 mode gave qualified = true.
- The reviewer found no mid-spin exit path or condition that could lock opening permanently. Rebirth resetting Q3 state in both modes is intended (it is the run boundary).

## Rev 6–7: Case Luck L1 and hidden odds (owner approval 2026-12-19)
See [[Luck L1 - Proposal]] for the decision.
- **Luck:** the Case Luck upgrade is now purchasable: 1,250 + 1,250k Case-Bux, max 12, resets at Rebirth. The draw uses the simulated rarity tilt (w·(1+k/100)^(i−lo), renormalised, then a uniform item within the rarity). At k = 0 it is the original draw path (identical RNG use). Description: "Slightly favors rarer finds."
- **Hidden odds:** removed the Odds button and view, the case contents preview toggle, the PossibleRewards strip and rarity % labels. Kept: case name, art and price, the quantity picker, the reel, the reward window and inventory.
- **Rev 7:** the upgrade log now records the price paid (`cost`) and `next_cost`. Before this it logged the next level's price.
- **Offline:** 65 scripts compile. Luck k = 0 draws are identical to the original over 50 seeded draws. At k = 12, every case's RTP matches `rtp_by_level.csv` (< 1e-9; exact in Python). Price list 1,250…15,000, total 97,500, limit 12, rebirth reset. The failing control fails, luau-lsp shows no new non-Roblox globals, and only TicketDeckV4 changed.
- **Studio (rev 6):** no odds or preview on desktop or iPhone 17 Pro portrait/landscape. Buying luck took 10,000 → 8,750, showing Lv. 1 and a next price of 2,500. The Upgrades layout fits on phone. Captures: `Evidence/Studio/rev6-*`. Not yet done in Studio: an opening with luck > 0.
- **Review (Codex `codex_2`, Astra low; the implementer was Helium): PASS, no material findings.** It checked all 1,949 item IDs, rarities and values and all 7 case prices and distributions against the reference, with a maximum k = 12 RTP of 95.7041 %. It confirmed the k = 0 RNG path, single-draw Multi-Open, rebirth reset and the spin and sale logic are intact, and that the removed views are unreachable. Diff reviewed: `Evidence/TicketDeckV4.rev5-to-rev7.diff`. The reviewer did not run Studio or the headless suite.

## Rev 8: RAP-ratio values, new case prices, luck to 100 (owner approval 2026-12-19)
- SHA `2854ae6a…`. Backup: `Backups/Q3 Prototype rev7 - before L2 values.rbxlx`. Diff: `Evidence/TicketDeckV4.rev7-to-rev8.diff`.
- Item value = round(0.01 × Roblox RAP snapshot) across 1,949 items in `CCOfficialCopyData01..08`. Case prices are 8/17/34/61/125/825/6,489 (`CCOfficialCopyCaseConfig`). Luck runs 0–100 with tilt 0.0012 per level, priced at 500 × 1.06^k.
- Helium checked offline: in-place RTP matches the sim, max-luck RTP ≤ 96 %, 65 scripts compile, the rule test passes and its control fails.
- Studio: luck prices 500/530/562…; Mythical charges 825; four item values match 0.01 × RAP.
- Independent review: see rev 9 (PASS).

## Rev 9: E1 luck curve and L4b character styles (owner approval 2026-12-19)
- SHA `8b13c7934a354c3d647902247aa8f071d6460a65d0916b9d828e3c469afe0ed7`. Backup: `Backups/Q3 Prototype rev8 - before L3 luck and L4b styles.rbxlx` (`2854ae6a…`). Implementer: Helium (Antigravity, medium); the first attempt on OpenCode free failed on its usage limit with no changes made.
- Only TicketDeckV4 changed: luck `growth` 1.06 → 1.1416 (all 100 levels total 1,992,058,058; luck still resets at Rebirth) and the 21 nonzero ClassicStyle `min` values from the L4b zero-start study (35 … 350,000). Diff: `Evidence/TicketDeckV4.rev8-to-rev9.diff`.
- Offline checks: the rest of the place is byte-identical; 65 scripts compile; the Q3 rule test passes and its control fails; `rev9_luck_style_test.luau` passes and the old 1.06 growth fails it; unknown globals unchanged at 538.
- Studio desktop Play:
  - Three luck purchases cost 500 / 571 / 652, the next price shows 744, and the wallet fell by exactly 1,723.
  - Temporary `InventoryRAP` overrides land on the right bands: 34 Classic, 35 Harbor blue wool, 110 Brick red wool, 2,400 Obsidian stone, 4,400 Ruby neon, 72,000 Aurora neon, 349,999 Aurora neon, 350,000 Pearl neon. The override was then reset to 0 (Classic).
  - No script errors. Play stopped and the place closed without saving; SHA unchanged.
  - Captures: `Evidence/Studio/rev9-*.jpg`.
- Phone layouts were not re-tested because rev 9 changes no UI; earlier phone checks cover the layout.
- **Independent review of revs 8 + 9 (Codex `codex_2`, ciram987 account, Astra low; implementer Helium): PASS, no findings.**
  - All 1,949 item values and the 7 case prices match.
  - Max-luck RTP is 85.07–95.90 %, under the 96 % ceiling.
  - Luck total is 1,992,058,058; Rebirth resets luck and keeps Multi-Open.
  - All 22 style thresholds match.
  - Only the 10 intended scripts changed since rev 7, and only TicketDeckV4 since rev 8.
  - Read-only source and data review; it ran no runtime tests of its own.
  - Owner-directed account. No quota lease: the router marked `codex_2` unverified because its readings matched `codex`.

## Rev 10: original case prices, Divine, per-tier values, click ×1.93 (owner approval 2026-12-19)
- SHA `aaaada5734df0f1e3a436a8621a3f8747bb5f2237710258875cbeabb819de329`. Backup: `Backups/Q3 Prototype rev9 - before L6b original prices.rbxlx` (`8b13c793…`). Implementer: Helium (Antigravity, medium). Source: Luck L1 Proposal → L6b.
- **Changes:**
  - Values for all 1,949 items come from L6b (per-tier multipliers on Rolimons RAP/value). Case prices are 2,500 / 5,000 / 17,500 / 50,000 / 125,000 / 250,000 / 1,000,000.
  - Ultimate is renamed Divine in all player-visible labels.
  - A tap pays round(1.93 × (base click + Q3 bonus)).
  - ClassicStyle thresholds run 0 … 1,100,000.
- **Offline checks:**
  - Only the 10 intended scripts changed; in-place RTP matches L6b (base 90 %, max 91.7–93.8 %).
  - 65 scripts compile; the existing tests and their controls pass.
  - `rev10_prices_click_test.luau` passes, and its 3 controls fail.
  - Unknown globals: 538.
- **Studio desktop Play:**
  - Taps: rank-0 tap pays 19; after QA JUMP, a rank-300 plain tap pays 2,914.
  - Case list: shows DIVINE and Common 2,500 each.
  - Mythical opening: charged 250,000 and gave Monster Bow Tie at 7,060 (the tier-6 minimum).
  - Q3 boost: HUD shows Boost 44/88 · +8,405 per click; the boosted tap paid 11,319 and spent one charge.
  - Style: inventory value 7,060 shows Sage wool.
  - No console errors. The place closed without saving; SHA unchanged.
  - Captures: `Evidence/Studio/rev10-*.jpg`.
- **Review round 1 (Codex `codex_2`, Astra low):** one P2 finding. The HUD showed the boosted "+8,405 per click" even with 0 charges, while taps paid the plain amount. Everything else passed: values, prices, RTP (base about 90 %, max 91.72–93.83 %), the Divine rename and the 10-script scope. QA JUMP's 500,000 cash is now below one Divine case (noted, not changed).
- **Rev 10.1 HUD fix:** SHA `942abcc056872def37bcf354d1c88ecad18ee5ff21a0cb41d2696563760d5882`, backup `Backups/Q3 Prototype rev10 - before HUD fix.rbxlx`. One line changed: with 0 charges the HUD shows +0. Implementer: Helium (low). Headless tests pass, including a new assertion with a failing control. Studio shows "Boost 0/88 · +0 per click" after QA JUMP.
- **Review round 2 (`codex_2`):** PASS.

## Rev 11: profitable cases, L7 S4 (owner approval 2026-12-19)
- SHA `50e0840118776c482a9dc57c171a6a75805adc0e8d43ce5725817e89acef0047`. Backup: `Backups/Q3 Prototype rev10.1 - before L7 profitable cases.rbxlx` (`942abcc0…`). Implementer: Helium (medium).
- **Changes:**
  - Values = round_half_even(rev 10.1 value × 138/90), all 1,949 items.
  - Luck tilt is 0.013 per level.
  - ClassicStyle bands run 0 … 1,800,000.
  - Prices, click ×1.93 and Divine are unchanged.
- **RTP:** base RTP is 138.0 % for every case. Max luck: Common 186.4, Uncommon 178.3, Rare 173.4, Epic 169.4, Legendary 155.8, Mythical 194.6, Divine 172.5 %.
- **Offline checks:** only 9 scripts changed; 65 compile; 4/4 headless tests pass and their controls fail; unknown globals 538. Tests that used to assert ≤ 96 % were updated to the S4 values.
- **Studio desktop Play:**
  - Common opening charged 2,500 and gave White Ninja Headband worth 5,216.
  - Sell confirmation paid 5,216; Open Again charged 2,500; wallet 10,216 as expected.
  - No console errors. The place closed without saving; SHA unchanged.
- **Review (Codex `codex_2`, Astra low):** PASS.
  - Values, thresholds, tilt and the 9-script scope match the spec.
  - The reviewer recomputed RTP and got the same results.
  - Headless tests pass with seeds 11 and 12.
  - Limitation: prior test-file snapshots were unavailable, so retention of every old assertion is unverified.
  - P3 note: profitable Divine farming is an intended S4 risk.
- **Rev 11.1 (owner request):** QA JUMP cash is now 10,000,000 (was 500,000), enough for 10 Divine cases.
  - SHA `19981699a2334d9edb231b9cbe8ad03c94b4417fd6e0d639893a3548b70d8b92`; backup `Backups/Q3 Prototype rev11 - before QA cash.rbxlx`.
  - One line changed; 65 scripts compile; all 4 tests pass and their controls fail.
  - Studio: after the jump, the wallet shows 10M and Q3 state is rank 300 / qualified. The owner was using the same Play session, so it was left open.

## Known limits / open items
- Multi-Open quantity > 1 was not exercised in Studio (the jump does not grant Multi-Open levels). It is covered only by the headless test.
- Touch input, audio and Reduced Motion timing were not re-verified (Reduced Motion is unchanged code).


## Playtest use
Use the A/B switch with the R2 playtest plan. Dump the log with `game.Players.LocalPlayer.PlayerScripts.Q3QA:Invoke("dump")` from the Client context to measure taps between openings, reel time, cash stalls and case choice. Do not save over the build. Close with Don't Save.

### Rev 9 max-luck Studio run (2026-12-19)
- **Setup:** QA JUMP cash was raised to 2.5B by a temporary in-memory patch to TicketDeckV4. It was reverted before closing and never saved; the file SHA is unchanged (`8b13c793…`).
- **Luck purchases:** luck was bought 0 → 100 through the real Upgrade button. It cost exactly 1,992,058,058, the last level cost 247,088,228, and the button then showed MAXED. Extra clicks were rejected.
- **Openings:** 8 Ultimate openings (6,489 each, 51,912 total), all paired natural open_end with no errors.

| Open | Item | Rarity tier | Value (Case-Bux) |
| --- | --- | --- | ---: |
| 1 | Viridian Domino Crown | 7 | 1,337 |
| 2 | Overseer's Eye | 6 | 441 |
| 3 | Gold Spartan | 7 | 1,147 |
| 4 | Green Glowphones | 6 | 186 |
| 5 | Crown of the Undead Hoard | 7 | 752 |
| 6 | Crazy Glasses | 6 | 411 |
| 7 | Hotdog Head | 5 | 124 |
| 8 | Tixvalk | 7 | 12,538 |

- **Result:** inventory value 16,936 (32.6 % of spend). Overhead VALUE and the Glacier neon style (11,000–18,000) matched. Ultimate value is concentrated in rare high-RAP items, so short runs return far below the ~90 % average.
- **Interrupted:** after open 8 the case window closed and the character moved without input from the test; the run stopped there.
- **Captures:** `Evidence/Studio/rev9-maxluck-*.jpg`.

## Rev 11.2 / 11.3 — I4 backgrounds in reel and reward (2026-12-19)
- Owner: use the existing I4 rarity background in the rolling and reward windows. RarityBackdrop hoisted unchanged and mounted per item rarity on reel tiles and reward art; CopyArtwork made transparent everywhere; thumbnail IsLoaded polled every 0.2 s (signal unreliable for cached images, which left name fallbacks up to 12 s in inventory).
- Rev 11.2 d4e54f9b… (Helium build): headless check + 4 tests pass. Studio desktop (Helium): backdrops per rarity in reel/reward/inventory, thumbnails loaded ≤~1 s, RarityFace count back to 0 on close, no console errors. Phone emulation not done (no emulator tool). Screenshots Evidence/Studio/rev11.2-*.jpg.
- Review round 1 (codex_2): P3 parked RarityFace stayed rendered. Rev 11.3 fe221f00… hides it when parked; tests pass. Round 2 (codex_2): PASS (static).
- Backups: rev11.1 - before I4 backgrounds; rev11.2 - before parked fix.

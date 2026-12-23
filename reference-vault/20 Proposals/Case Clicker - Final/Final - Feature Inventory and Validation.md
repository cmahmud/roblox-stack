# Case Clicker Final — feature inventory

## File and provenance

- Final v1.0: `Studio Test Build/Case Clicker - Final.rbxlx`. SHA-256 `ef395e16e81ce9ce8010b2a915d27a63a8a4ca0dc583b279998af779b0175369`.
- Byte-identical to approved Main v1.1, with a separate byte-verified rollback under Backups. No new game code or ports were needed to retain the latest approved playable features. Prior files were not edited.
- Complete Saved Catalogue Studio Preserved `7ed090bf…` → Q3 rev 11.3 `fe221f00…`: just ten source bodies (TicketDeckV4, case config and eight reward shards). Q3 → Main v1.1: TicketDeckV4 only, removing the phase/“Case opening…” band. All 21,857 serialized objects and non-source properties, including the later saved terrain, are unchanged. The 2,692-entry lookup catalogue and 1,949 in-session case reward IDs are different counts; the latter has the Q3-approved values.
- Studio-only controls `QA: Q3/BASE`, `QA: JUMP` and `PlayerScripts.Q3QA` (`mode/jump/dump/state`) remain; remove them before release. No publishing, uploads, actual purchases, production persistence, ownership grants or real live RAP feed.

## Inventory

“Present” means connected code in this saved file, not blanket runtime verification. **Final Studio** identifies tests actually performed on this exact file. **Prior Studio** identifies different saved builds; it does not imply every item or path was retested.

| Workstream | Status in Final | Source and native proof |
|---|---|---|
| World / Build 11 | Present; original standalone world preserved | Later saved terrain is the exact inherited world; all 30 Build 11 world script bodies still match. Final Studio spawned at the waterwheel and rendered the world. Full region/vehicle/weather QA was not repeated. |
| Ticket Deck / I4 | Present | Final Studio earned-inventory tile had the native art, in-game value and I4 faceted rarity art. Source retains sort/filter, selection, lock-safe sale; earlier Inventory I4 tests cover large grids and quantity/bulk interactions, not rerun exhaustively on Final. Desktop RAP sort actually means Stack Value. |
| U3 / Cases Quantity | Present; superseded old U3 mandatory full-level quantity | `Stack.roll`, `Qty.quote/debit`, exact spend and canonical receipt checks. Multi-Open starts at 1, is bought with whole Tix and sets a maximum, not a mandatory quantity; one item selected per stack. Final Studio desktop and portrait used quantity ×1 at 2,500, and Open Again charged once without reopening the picker. R8 instant path remains unavailable by Q3. Live higher-quantity purchase and physical keyboard not repeated. |
| Rebirth R1 | Present | `rebirth.arith`, `InventoryModel:rebirthSnapshot/rebirthReset`, `snapshotRebirth/commitRebirth`. 1B gate; exact fractional accumulation; locked excluded/retained; standard resets; persistent for the session only. Final Studio at 8,356 cash +1,112 unlocked displayed 9,468 and disabled Rebirth. Full crossing/reset not repeated natively in Final; prior Rebirth R1 fixture covers it. |
| Settings S1 | Present for local settings; older mock controls excluded | Four categories viewed in Final. Scale/transparency, overhead display, local audio/FX/reduced motion, confirm-sale/reset retained in source. Final Studio observed Confirm item sales ON and corresponding sale modal. Prior S1 has finer audio/FX tests. Auto-Sell preview, mock entitlement, radio and incoming trade controls not reactivated in Final. |
| A1 | Present as catalogue references; original placeholder pool superseded | All 31 archived official references preserved. 22 original items are not injected into earned stock. |
| A2 | Present through native path | Paper Hat and Nerd Glasses samples vetted earlier; A2 weld-only was superseded by A3 actual fit. Final Studio tested Paper Hat exact record. |
| A3 | Present via newer L8/L9 preview; originals superseded | Prior desktop Paper Hat/Nerd Glasses R6/R15 and Blackglass placeholder fit work. Final tested Paper Hat native thumbnail and on-demand R6 plus R15. Blackglass is not a current official reward. |
| A4 | Present | All 40 archive official IDs overlap current data; earlier verified metadata checks retained. No market or permissions expansion. |
| A5 | Present through L1+ | Explicit User/1 opt-in live browse and local paged index retained. Exact Final Studio verified one live Roblox lookup, via Verify Selected Record for Paper Hat; did not re-test full live browse pagination. |
| A6 | Present, scoped | Local, exact-ID current-character Wear/Restore allowlist: Paper Hat and Nerd Glasses only. Both proven on the prior A6 v4 desktop. Final verified Paper Hat eligibility/control, not an actual avatar mutation. |
| C1 | Present; old thresholds superseded | Clean R6/no account outfit. Final Studio spawned plain and changed to wool as earned item value changed; Q3 L7 S4 thresholds retained. Not every material tier visibly retested. |
| L1 | Present, narrower wear policy | Native metadata and browse survive; the temporary six-ID standalone wear lane was not merged. Final uses the prior C1/A6 two-ID scope. Native try-on is not equivalent to equipping every earned copy. |
| L2 | Present | Live/scoped catalog paths, independent off-sale classification, and historical references. |
| L3 | Superseded data/size; present lookup | 335-item prototype superseded by the 2,692 item saved index. |
| L4 | Present through later catalogue | Distinct Limited/Limited U filters and iconic families; prior 489 count superseded. |
| L5 | Present in later UI | Thumbnail-led bounded screen and its separate labels. Final Studio surfaced the classifications and dated-price disclaimer. |
| L6 | Present with later layout / dated snapshots | Responsive browse and detail; no live RAP claim. Price of listed item and dated RAP are separate. |
| L7 | Present with expanded 9th shard | 2,320 dated RAP snapshots, 372 unknown; no backfilling with made-up values. Q3 case values are labelled local in-game amounts, not these snapshots. |
| L8 | Present, guarded | Native thumbnail eligibility, held/pending and no-art states. Not a claim about universal readiness. |
| L9 | Present, exact browser inherited | Final Studio 2,692 matches/169 pages, Paper Hat exact search and verified thumbnail, on-demand R6/R15; preview reflow in both iPhone 17 Pro orientations. Prior L9 verified 15 items, all eight supported rigid types across both rigs; Final rechecked only Paper Hat. |
| Main Session Progression | Present; initial wallet superseded from 0 to 10K | Final Studio 10K/0 Tix and bare character, then one paid opening, one 3,356 in-game credit (7,500→10,856), SOLD receipt, repeat opening and earned inventory. Wallet and item value remain separate. No persistence. |
| Balanced Cases and Character Materials | Present; economy/material thresholds superseded by approved Q3 | Same 1,949 reward IDs by exact comparison. New values/config and style bands active. Unobtainables intentionally excluded from cases. |
| Reel Artwork / Speed / Midpoint | Present | Final Studio native art on moving desktop and phone reels, physical lid, clean reward, 8.0→7.9 speed purchase. Code retains 50-level 3s floor and midpoint brake; earlier exact midpoint fixture/cap coverage counted separately. The older standalone Reel Loading and Speed is superseded. |
| Q3 / Main v1.1 | Present | Approved Luck 0–100%, projected total ~1.99B, 0.013 tilt; 2017 prices and Divine, Rolimon’s-derived local values, 138% target base RTP, discovery-linked bonus, hidden odds, spin lock, I4 visual layers, no “Case opening…” band. Final Studio blocked Settings during spin, showed QA controls and bought Luck 0→1 and Speed 0→1 for exact combined in-game 1,500. No actual commerce. |
| Marketplace M1 | Intentionally excluded | Paused standalone fork, not merged. |
| Trading | Intentionally excluded | Not started; Trading Slots and request switches do not enable it. |
| Skip Animation | Intentionally excluded from play | Unavailable in Settings, no bypass during tested spin; legacy copy remains in some UI. Do not re-enable dormant path from older demo. |
| Purchases / passes / boosts / codes | Intentionally inactive | Shop concept/panels do not imply working production transactions, entitlements or redemption; no mocked ownership grants reintroduced. |

## Open product decisions and test gaps

1. Earned-item wear: keep existing two-item catalogue try-on only, or design real Inventory equip for a vetted subset of earned copies? Decide independently whether to add a reward-window shortcut after Inventory wear works. Ignore the legacy Main note saying that ordinary Inventory equips today; Final actually shows “Wear unavailable.”
2. Auto-Sell: stay unavailable (recommended pending design), or bring back **only** the older S1 non-mutating eligibility preview? No automatic value/ownership changes authorized by either choice.
3. L1's older broader temporary wear allowlist and sample-only rigs, A1 local art fixtures, U2 independent batch rolls, mock shop/entitlement controls and historical reference-only/new metadata items were not automatically revived. Q3 explicit no Skip, Marketplace pause and unreleased Trading are not open merge questions. A rights review and removal of QA tools are required for future release. A narrower polish issue is stale Skip help text/desktop RAP sort label, not a gameplay port.
4. Outstanding verification: actual 1B rebirth commit, high-count native Multi-Open, full Settings controls/audio, landscape case flow (landscape catalogue checked), live provider paging, both live-character Wear/Restore operations, physical mobile, every asset/world route, and no claim of exhaustive QA. Studio was left on Final in Play after active-user guard detected activity; tests were session-only and no save operation was issued.

## Review
- Reused three Case Clicker workers for read-only feature extraction (runtime model/effort not exposed).
- Formal independent T3 `codex_2` review on the exact file: PASS for local-only scope, no blocking regression; one P3 incorrect older Equip documentation. Executed GPT-6.3 Astra confirmed by run history; actual effort not exposed.

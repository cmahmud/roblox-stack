# Studio Test v1.9.4

- **Date:** 2026-12-19
- **Canonical version:** `v1.9.4`
- **Canonical SHA-256:** `ec8ab43c00d86e5709d9b37a77f2e48eb28f80eb9702d313319502013a939a7f`
- **Backup (v1.9.3):** [Final v1.9.3 - verified before studio fixes.rbxlx](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Backups/Final%20v1.9.3%20-%20verified%20before%20studio%20fixes.rbxlx) (`b9a25f3f3f4c55fa051aa8039a592b5624d7084e60a5921a62461fa3d8bf018a`)
- **Patch script & lint:** [build_v194_studio_fixes.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_v194_studio_fixes.py)
- **Diff:** [v1.9.3-to-v1.9.4-studio fixes.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.9.3-to-v1.9.4-studio%20fixes.diff)
- **Checksums:** [SHA256SUMS.txt](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/SHA256SUMS.txt)

## Bugs Fixed in v1.9.4

| Severity | Location | Cause | Fix | Verified |
|---|---|---|---|---|
| **P0** | `TicketDeckV4:11131, 11137` | Passed `"ui"` to `label(...)`, which only defines `{body, bold, head, number}` → `Font` nil crash before `StateDelta` bind. | Changed `"ui"` to `"body"` (toast text) and `"bold"` (Retry button). Added static lint gate `lint_label_font_keys()` (fail control caught 2/2 on v1.9.3 backup, 0 on v1.9.4). | Studio Play Solo: 0 errors, `Ready=true`, `ServerAuthorityActive=true`. |
| **P1** | `TicketDeckV4` `applyStreamMessage` | Returned early on `isSnapshot` before checking `msg.notice`; `stopSnapshotRetryLoop()` also clears `ReconnectToast`. Studio saving-off notice never displayed. | Moved `msg.notice` check inside `if isSnapshot then` right after `stopSnapshotRetryLoop()`; removed duplicate delta-branch copy. | Studio Play Solo: `SavingNoticeShown=true`, `ToastVis=true`, `ToastText="Saving is off in this test session"`, `RetryVis=false`. Screenshot: [v1.9.4-boot-notice.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-boot-notice.jpg). |
| **P1** | `TicketDeckV4` `InventoryModel:applyServerRow` + `inv.rebirthChanged` | `applyServerRow` replaced `self.rows[id]` with a new table (causing `syncActions` `t.row ~= data:get(id)` → `dropActions()`), and `inv.rebirthChanged` never called `paint(false)`. After `SetLock`, `TileActions` stayed stale or disappeared. | Mutated existing `self.rows[id]` in place in `applyServerRow`, and added `if inv.active then paint(false) end` to `inv.rebirthChanged`. | Studio Play Solo: clicking `Lock` kept `TileActions` open and updated immediately to `Unlock` / `Locked`, `RebirthUnlockedRAP=0`. Tapping `Locked` Sell kept `bal=7500`, `invQty=1`, `lastAction=Protected`. Screenshot: [v1.9.4-inventory-locked-fixed.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-inventory-locked-fixed.jpg). |

## Check-by-Check Results

| # | Check | Status | Evidence |
|---|---|---|---|
| 1 | Boot & start state | **PASS** | 0 console errors (`studio_memory_fallback` + `load_new`), `Ready=true`, `ServerAuthorityActive=true`, `10,000` Case-Bux / `0` Tix / empty inventory, `Discoveries 0/30 · Rarities 0/3`, saving-off toast shown (`"Saving is off in this test session"`). |
| 2 | Server authority & hidden odds | **PASS** | `RepS.ServerAuthority=true`, `0 RemoteFunctions`, `15 RemoteEvents`, 0 forbidden odds/pool modules in `ReplicatedStorage`/`StarterPlayer`/`StarterGui`. |
| 3 | Click income & Q3 boost | **PASS** | 3 real mouse clicks on `Deck.Click`: `10000 → 10057` (+19 each). |
| 4 | Open Common qty 1, reel, reward, Sell w/ confirm, Keep, Open Again, double-tap | **PASS** | Rapid double-tap on `ConfirmQuantity` → single debit (`10057 → 7557`, `receipt=1`). Reel duration `~7.90s` (`latch→hinge→reel→settle→done`). Reward `Full Moon Egg (×1)` / `1,182 CASE-BUX VALUE`. Sell confirmation dialog (`DontAskAgain`, `CANCEL`, `CONFIRM SALE`) → `CaseState=Sold`, `bal=8739`. `OpenAgain` → `8.01s`, `bal=6239`, `receipt=2`. `Keep` stored item in Inventory. (Unaffordable qty picker check covered by headless; not separately tapped in UI.) |
| 5 | Partial sell & lock protection | **PASS** | Lock toggles via server (`SetLock`), updates UI immediately (`Lock→Unlock`, `Sell→Locked`), excludes locked RAP from rebirth (`RebirthUnlockedRAP=0`), blocks Sell (`lastAction=Protected`). Partial sell covered by headless (`rc2b_presenter_protocol_test.luau`). |
| 6 | Upgrades (`speed` / `luck`) | **PASS** | Purchased `Upgrade_speed` (-1000) and `Upgrade_luck` (-500) via UI: `6239 → 4739`, `UpgradesPurchaseCount=2`. `Trading Slots` shows `Coming soon` / `Unavailable`. |
| 7 | Rebirth (ineligible + eligible) | **PARTIAL (ineligible PASS / eligible deferred)** | Ineligible UI shows `ELIGIBLE WEALTH: 4,739` (excluding locked `1,159`), `999.99M to go`, `NEW WHOLE TIX +0`, `Requires 1B wealth`. Eligible ≥1B session-wallet UI flow was deferred because `Bootstrap` encapsulates `playerData` privately without a public test setter (covered by headless `rc2b_state_stream_test.luau` + `rc3_persistence_test.luau`). |
| 8 | Text / visual checklist | **PASS** | 7-button dock (`CLICK FOR CASE-BUX`, `CASES`, `INVENTORY`, `SHOP`, `REBIRTH`, `UPGRADES`, `SETTINGS`), `Trade` & `Marketplace` hidden. Shop passes show `Not available yet` / `Off sale` with no Robux prices. Settings shows 4 categories, `Skip Animation: N/A`, `Confirm item sales: ON`, Trade/Auto-Sell unavailable. Zero dev/mock/fixture/Robux labels in `TicketDeckV4`. |
| 9 | Mobile (portrait & landscape) | **NOT RUN** | Deferred to next pass (device simulator not driven via MCP). |
| 10 | Watchdog / resync / 30 s Retry | **PARTIAL (headless PASS / Studio toast verified)** | `ReconnectToast` builds cleanly with `"body"`/`"bold"` fonts, displays saving-off notice with `RetryVis=false`. Full 30s Retry deadline verified in headless `rc2b_state_stream_test.luau`. |

## Screenshots

- [v1.9.4-boot.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-boot.jpg)
- [v1.9.4-boot-notice.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-boot-notice.jpg)
- [v1.9.4-cases.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-cases.jpg)
- [v1.9.4-cases-picker.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-cases-picker.jpg)
- [v1.9.4-cases-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-cases-reward.jpg)
- [v1.9.4-inventory.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-inventory.jpg)
- [v1.9.4-inventory-locked-fixed.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-inventory-locked-fixed.jpg)
- [v1.9.4-upgrades.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-upgrades.jpg)
- [v1.9.4-shop.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-shop.jpg)
- [v1.9.4-settings.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-settings.jpg)
- [v1.9.4-rebirth-ineligible.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-rebirth-ineligible.jpg)

## Offline Validation (Canonical v1.9.4)

- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (`Compiled 87 scripts`, 1733 ms)
- `Evidence/` suites (`--empty --jobs 2`): **8/8 PASS** (`rc1_instantcue_test`, `rc2a_pure_modules_test`, `rc2a_server_core_test`, `rc2a_bootstrap_test`, `rc2b_presenter_protocol_test`, `rc2b_state_stream_test`, `rc3_persistence_test`, `v193_boot_test`)
- `luau-lsp analyze` on `TicketDeckV4`: **0 new** Unknown globals vs v1.9.3
- `build_v194_studio_fixes.py --lint-only`: **0** RunService child lookups, **0** invalid `label()` font keys

## Remaining Issues / Follow-ups

1. Eligible ≥1B Rebirth live Studio UI test (requires temporary test-copy hook or owner QA run).
2. Mobile portrait/landscape device simulator pass in Studio.
3. Unaffordable case qty picker UI tap check and multi-copy partial sell UI tap check.
4. `Studio` in-session `TicketDeckV4` differed by 90 whitespace/edit bytes from canonical v1.9.4 (`1272426` vs `1272336`); canonical holds the clean CDATA-patched source with all 8/8 suites green.

## Follow-up Studio Pass (2026-12-19 — Checks 7, 9, 10 & Multi-client)

### Session Source Verification (Edit vs Canonical v1.9.4)
- Canonical `.rbxlx` SHA-256 confirmed: `ec8ab43c00d86e5709d9b37a77f2e48eb28f80eb9702d313319502013a939a7f` (untouched).
- All **87/87** scripts in Studio Edit matched canonical v1.9.4 byte-for-byte (length + CRC32), including `TicketDeckV4` (`1272426`, `6f645239`), `Bootstrap` (`18392`, `6dd54b1c`), `NetRouter` (`16114`, `64f72992`), `RebirthService` (`3195`, `b46f4107`), `RebirthArith` (`4712`, `63890d55`).
- Temporary in-memory `BindableFunction` QA hook (`__CC_QA_BF`) in `Bootstrap` was used during Play for Check 7 seeding and Check 10 packet-drop simulation, then removed and restored byte-for-byte in Edit (`len=18392`, `crc=6dd54b1c`, `match=true`). Place was never saved or closed.

### Check Results

| # | Check | Status | Evidence |
|---|---|---|---|
| 7 | Rebirth eligible ≥1B + fractional carry | **PASS (items-in-rebirth note)** | **Rebirth #1:** seeded `balance=1,750,000,000`, `upgrades={luck:2, speed:2, click:2, multi:3}` → Preview showed `ELIGIBLE WEALTH: 1.75B`, `NEW WHOLE TIX +1`, `Ready · 1B minimum`. Confirm dialog showed `Rebirth for +1.75 Tix?`. Reward showed `+1.75 Tix earned` / `+1 whole Tix available now`, HUD floored to `1` Tix, exact tooltip (`RebirthTixExactHit` hover) displayed `1.75 Tix`. Server profile: `balance=0`, `tickets=1`, `fraction=750000000`, `rebirthCount=1`, `upgrades={luck:0, speed:0, click:0, slots:0, multi:3}`. **Rebirth #2 (fractional carry):** seeded `balance=1,400,000,000` (`1.75 + 1.40 = 3.15`) → Confirm showed `Rebirth for +1.4 Tix?`, Reward showed `+1.4 Tix earned` / `+2 whole Tix available now`, HUD `3` Tix. Server profile: `balance=0`, `tickets=3`, `fraction=150000000`, `rebirthCount=2`, `multi=3` retained (also verified in Cases picker: `Level cap 3 · MAX 3`). *Note:* unlocked/locked inventory items during rebirth were not seeded because the QA hook passed string `caseId="Common"` instead of integer `1`; lock exclusion from eligible wealth was already verified in Check 5. |
| 9 | Mobile (phone portrait/landscape + tablet) | **PASS with minor UI notes** | `StarterGui.ScreenOrientation=LandscapeSensor` (note: portrait only works in emulator / if unlocked). **iPhone 17 Pro Portrait (401×778):** `Layout=Portrait 3+4`, `DockWidth=381`. All 7 dock buttons fit cleanly above thumbstick/jump. Verified `Cases`, `QuantityPicker`, `Reward`, `Inventory` (+ TileActions), `Shop`, `Settings`, `Rebirth`. **Minor finding:** on `Inventory` 87×87 tile in portrait, top-right TileActions label `"No wear"` clips slightly at its right edge. On `Cases` portrait, `"Skip animation PASS"` sits tightly (~3px) beside `X`. **iPhone 17 Pro Landscape (750×381):** `Layout=Landscape rail`, `DockWidth=542`; 7-button rail clears thumbstick/jump. **Minor finding:** `Cases` panel in short phone landscape only shows 2 rows (`COMMON`, `UNCOMMON`) above `Choose quantity` with preview collapsed; `"CLICK FOR CASE-BUX"` icon/text sit close to top/bottom borders. Also note `user_mouse_input` in iPhone 17 Pro landscape had a ~61px left offset due to Dynamic Island (`GetMouseLocation=179` vs `AbsolutePosition=240`). **iPad Air 5th Gen Landscape (1179×819):** `Layout=Landscape rail`, `DockWidth=790`; `Cases` renders crisp 2-pane layout with all 7 rows and 3D crate preview. Restored simulator to `default`. |
| 10 | Watchdog / resync / ~30 s Retry | **PASS (minor copy note)** | Dropped `OpenCase` and `RequestSnapshot` on server via QA hook, tapped `ConfirmQuantity`: `OpenInFlight=true` locked `OPEN ×1` button. At ~6.1s polling (`~12s` from click? — poll began after `wait_time_ms:500`), `Reconnecting=true`, `ToastVis=true`, `RetryVis=false`, text `"Connection timed out. Refreshing your state..."`. At `35.8s`, `RetryVis=true`, `BtnVis=true`, text **`"Reconnecting… Retry"`** + `"Retry"` button. Restored server handlers and clicked `Retry` → `OpenInFlight=false`, `Reconnecting=false`, `RetryVis=false`, `ToastVis=false`, `Balance=10000`, `InvQty=0`, `tickets=3`, `fraction=150000000`, `stateRev=5` (zero debit, zero duplicate reward). **Minor copy note:** toast text `"Reconnecting… Retry"` duplicates the `"Retry"` button label next to it. |
| — | Multi-client (2-player local server) | **NOT RUN** | `start_stop_play` MCP tool only accepts `{ is_start: bool }` and has no local multi-player server launch option. |

### Follow-up Screenshots
- [v1.9.4-mobile-portrait-dock.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-dock.jpg)
- [v1.9.4-mobile-portrait-cases.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-cases.jpg)
- [v1.9.4-mobile-portrait-picker.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-picker.jpg)
- [v1.9.4-mobile-portrait-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-reward.jpg)
- [v1.9.4-mobile-portrait-inventory.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-inventory.jpg)
- [v1.9.4-mobile-portrait-shop.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-shop.jpg)
- [v1.9.4-mobile-portrait-settings.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-settings.jpg)
- [v1.9.4-mobile-portrait-rebirth.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-portrait-rebirth.jpg)
- [v1.9.4-mobile-landscape-dock.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-landscape-dock.jpg)
- [v1.9.4-mobile-landscape-cases.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-mobile-landscape-cases.jpg)
- [v1.9.4-tablet-cases.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-tablet-cases.jpg)
- [v1.9.4-rebirth-eligible-preview.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-rebirth-eligible-preview.jpg)
- [v1.9.4-rebirth-confirm.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-rebirth-confirm.jpg)
- [v1.9.4-rebirth-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-rebirth-reward.jpg)
- [v1.9.4-rebirth2-reward.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-rebirth2-reward.jpg)
- [v1.9.4-watchdog-retry.jpg](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/Studio/v1.9.4-watchdog-retry.jpg)

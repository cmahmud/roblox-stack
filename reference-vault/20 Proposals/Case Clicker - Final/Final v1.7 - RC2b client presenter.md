# Case Clicker Final v1.7 — RC2b Client Presenter

- **Base backup:** `Backups/Final v1.6.2 - verified before RC2b.rbxlx` (`45b98624e89010d8b3b748fa3afd4eb6ab33b664ee0aeb4e1ff97da513b227fd`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`ed0e66fb43116a0caf8036be083f08a7de109c394f247da79edda0230d2a2fc2`)
- **Diff:** [v1.6.2-to-v1.7-RC2b.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.6.2-to-v1.7-RC2b.diff) (`3,457` lines; CDATA-preserving raw XML patch)
- **Build script:** `/private/tmp/cc-rc2b/build_rc2b.py` (regenerated [place_sources.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/place_sources.luau) with `30` RC2a/RC2b scripts)
- **Offline only:** No Roblox Studio/MCP, no network, no publishing, no DataStore (`USE_DATASTORE = false` — RC3).

## 1. Changed & Removed Scripts / Instances
### Modified (CDATA-only)
1. `ServerScriptService/Services/Bootstrap` — default `ReplicatedStorage` attribute `ServerAuthority = true`; passes `highestUnit = registry.highestUnit` to `PlayerDataService.new(...)`.
2. `ServerScriptService/Services/EconomyService` — added `buildReelStrip(rng, 8)` (uniformly sampled display-only decoys from pool rows; NO weights/odds/tickets); `openCase` result `data` now includes `reelStrip`, `invRow`, `highestUnit`, and `lastReceipt`.
3. `ServerScriptService/Services/PlayerDataService` — accepts optional `highestUnit` in `.new(deps)` and includes it in `snapshot(profile)`.
4. `StarterPlayer/StarterPlayerScripts/TicketDeckV4` (`1,253,500` → `1,256,579` bytes) — converted into a strict server-authoritative presenter:
   - Added `NetClient` bridge to `ReplicatedStorage/Remotes` + `Shared/Protocol` + `Shared/CaseDisplayCatalog` with monotonic `requestId`s, `normalizeServerItem`, `showNetError` toast/attribute feedback, `applyServerSnapshot`, and `applyServerDelta`.
   - Every wallet/Tix/inventory/lock/sell/open/open-again/upgrade/multi-open/rebirth/click/settings mutation goes through RC2a remotes (`Click`, `OpenCase`, `OpenAgain`, `Sell`, `SetLock`, `BuyUpgrade`, `BuyMultiOpen`, `RebirthQuote`, `RebirthCommit`, `SetSetting`).
   - Removed all client-side RNG, luck tilting, `Stack.roll`, `q3TapOutcome`/`q3RecordOpening`/`q3ResetRun`, `InventoryModel:grantCopy`/`:lock`/`:sell`/`:rebirthReset`, `Qty.debit`/`Qty.credit`, `Upgrades Model:buy`/`:resetStandard`, and `OfficialRegistry` / `CCOfficialCopy*` dependencies.
   - Kept all UI layout, art, sounds, animation timing (`max(3.0, 8.0 - 0.1 * speed)` with midpoint deceleration), spin lock, quantity picker, sale confirmations, Rebirth quote/confirm flow (server `quoteVersion`), and Swordpack local equip (RC6 moves equip).

### Removed Client-Visible Instances (Hidden Odds)
Deleted 9 `ModuleScript` children of `StarterPlayer/StarterPlayerScripts/TicketDeckV4` (`95` → `86` total scripts):
- `CCOfficialCopyCaseConfig`
- `CCOfficialCopyData01` .. `CCOfficialCopyData08`

### Verified Retained Client-Side Data
- `CCLiveCatalogueL9/L7CatalogueData01..09` (`2,692` entries): verified zero case pool/weight data. Only 3 substring hits exist, all Roblox accessory display names: `Take a Chance` (`L7CatalogueData01:134`), `Lightweight Top Hat` (`L7CatalogueData02:298`), `Tickets Tie` (`L7CatalogueData07:36`).

## 2. Grep Proof
### `TicketDeckV4.patched.luau`
| Pattern | Result |
|---|---|
| `math\.random`, `Random\.new`, `:NextNumber`, `:NextInteger` | **0 hits** |
| `Stack\.roll`, `luckTiltWeights`, `luckNormalizedOdds`, `luckPickRarity` | **0 hits** |
| `CCOfficialCopyCaseConfig`, `CCOfficialCopyData` | **0 hits** |
| `Qty\.debit`, `Qty\.credit`, `grantCopy` | **0 hits** |
| `balance\+=`, `q3TapOutcome`, `q3RecordOpening`, `q3ResetRun` | **0 hits** |
| `model:buy\(`, `inventory:sell\(`, `inventory:rebirthReset\(`, `data:lock\(`, `data:sell\(`, `upgrade\.model:resetStandard` | **0 hits** |
| `tickets=` | Only declaration (`:588`) and `setWholeTix` mirror (`:867`) |
| `balance=` | Only `setCaseBux` fallback (`:3371`), log payload (`:4728`), read-only local in `Model:quote` (`:8727/8729/8740`), unused `io.set` callback (`:9203`), and `syncBalanceMirror` (`:10868`) |

### Client-Visible Containers (`ReplicatedStorage`, `StarterPlayer`, `StarterGui`, `Workspace`)
- Forbidden instance names (`CCOfficialCopy*`, `CaseConfig`, `RewardPools`): **`[]` (0 hits)**
- Forbidden code/table strings (`7756200`, `luckTiltWeights`, `luckNormalizedOdds`, `luckPickRarity`, `CCOfficialCopyCaseConfig`, `CCOfficialCopyData0`): **`[]` (0 hits)**

## 3. Offline Verification Results
- **XML parse:** PASS (both `ET.parse` and `rbx-headless`)
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **`PASS` (`Compiled 86 scripts`, `1825 ms`)**
- `rbx-headless --empty --jobs 2 Evidence/rc2a_*.luau Evidence/rc2b_presenter_protocol_test.luau`: **`4/4 passed in 56 ms`**:
  - `rc2a_pure_modules_test.luau`: PASS (`23 ms`)
  - `rc2a_server_core_test.luau`: PASS (`22 ms`)
  - `rc2a_bootstrap_test.luau`: PASS (`35 ms`) — updated TEST 1 to verify default `ServerAuthority == true` and kill-switch `false` → `UNAVAILABLE`
  - [rc2b_presenter_protocol_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2b_presenter_protocol_test.luau): PASS (`21 ms`) — verifies `OpenCase` reward stack + 8-item display-only `reelStrip` (no forbidden keys) + spoofed `price` rejection, `OpenAgain` unaffordable → `INSUFFICIENT_FUNDS` keeping prior receipt, `RebirthCommit` stale `quoteVersion` → `STALE_QUOTE` + fresh commit snapshot, `SetLock`/`Sell` locked & stale rejections + valid payout, and `CaseDisplayCatalog` shape.

## 4. Studio Verification Script (for Parent)
Run in official Roblox Studio with **Start Server / Players = 2** (local test, unpublished):
1. **Flag & hidden-odds check:** Inspect client `ReplicatedStorage` and `PlayerScripts/TicketDeckV4`.
   - *Expected:* `ReplicatedStorage:GetAttribute("ServerAuthority") == true`; `CCOfficialCopyCaseConfig`, `CCOfficialCopyData01..08`, `ServerScriptService/Config/CaseConfig`, and `RewardPools` are **absent** on clients. `ReplicatedStorage/Shared/CaseDisplayCatalog` and `Remotes` exist.
2. **Initial sync & click coalescing:** On Player 1, tap the Click button rapidly ~10 times.
   - *Expected:* Balance increases on server-pushed `StateDelta` (`+19` per base click at Lv. 0), floating `+19` feedback displays, Player 2's balance stays independent at `10,000`.
3. **OpenCase & reel animation:** On Player 1, open Case 1 (`Common`, qty `1`).
   - *Expected:* Debit of `2,500` arrives from server; reel spins for ~`8.0s` (or `0.2s` reduced motion) using server-provided `reelStrip` decoys and stops on the server-chosen winner; reward card shows item name, `×1`, combined RAP, `OPEN AGAIN`, `SELL`, `KEEP`.
4. **OpenAgain shortfall → quantity picker:** Drain balance below `2,500` (e.g., buy upgrades/cases), then click `OPEN AGAIN` on a held reward/sold card.
   - *Expected:* Server rejects with `INSUFFICIENT_FUNDS` (`LastNetErrorCode` attribute + status notice), quantity picker reopens, prior receipt stays intact.
5. **Lock & Sell:** In Inventory, lock an item, attempt sell (no action/rejected), unlock it, sell it.
   - *Expected:* Locked stack cannot be sold; unlocked sell credits exact payout from server `Sell` response and updates HUD balance.
6. **Upgrades & Rebirth stale quote:** Buy a Click upgrade on Player 1; open Rebirth modal (requires ≥1B eligible wealth in a test session), observe `RebirthQuote`, click `Click` or mutate state before confirming if testing stale quote.
   - *Expected:* Upgrades deduct via server `BuyUpgrade`; `RebirthCommit` with stale `quoteVersion` returns `"Quote changed"` / `STALE_QUOTE` without resetting state; fresh quote commits cleanly and retains locked items + Tix + `multi`.
7. **Settings sync & Swordpack local equip:** Toggle `overheadRap` or `uiScale` in Settings; if holding Swordpack (`19398258`), verify local Studio R6 torso equip preview still operates unchanged (RC6 migrates equip).
   - *Expected:* Settings apply visually immediately and sync via `SetSetting` `StateDelta`. Zero console errors.

## 5. v1.7.1 — RC2b Fixes (Offline)
- **Base backup:** `Backups/Final v1.7 - verified before RC2b fixes.rbxlx` (`ed0e66fb43116a0caf8036be083f08a7de109c394f247da79edda0230d2a2fc2`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`940834c0832d9b4c3993ca793fe6a547bce4905848a8f331d33b82ac1f59b9b4`)
- **Diff:** [v1.7-to-v1.7.1-RC2b fixes.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.7-to-v1.7.1-RC2b%20fixes.diff) (`596` lines; CDATA-only XML patch)
- **Build script:** [build_rc2b_v171.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_rc2b_v171.py) (regenerated [place_sources.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/place_sources.luau))

### Fixes Applied
1. **P1 — Absolute inventory state & monotonic `stateRev` idempotency:**
   - Added per-player monotonic `stateRev` in `PlayerDataService`, bumped on every mutation across `EconomyService`, `InventoryService`, `UpgradeService`, `RebirthService`, `EquipService`, and `NetRouter` (`SetSetting`/`ResetSettings`).
   - `InventoryService:sell` returns authoritative `remainingQty` and `invRow` (when partial); `setLock`/`equip`/`unequip` return `invRow` where applicable.
   - `TicketDeckV4`: replaced subtracting `InventoryModel:applyServerSell` with absolute `applyServerQuantity`; `applyServerSnapshot`/`applyServerDelta` ignore stale/duplicate `stateRev <= serverStateRev` and apply `invRow`/`remainingQty` directly.
2. **P1 — Quantity picker after `OpenAgain` shortfall:**
   - `TicketDeckV4` `start()` sets `dispatchFrom = picked and 0 or from`, so confirming a revised qty from the picker always dispatches `OpenCase{caseId, newQty, new requestId}` rather than retrying `OpenAgain` with the old receipt qty; cancelling retains the prior receipt.
3. **P2 — Settings reset server routing & rollback:**
   - Added `ResetSettings` to `Protocol.ClientEvents` and `NetRouter` (category validation, explicit `confirmed == true` required for `"All"`, bumps `stateRev`).
   - `Bootstrap` attaches authoritative `settings` and `stateRev` to rejected `SetSetting`/`ResetSettings` error deltas; `TicketDeckV4` rolls back optimistic edits/resets when `delta.stateRev >= serverStateRev`.
4. **P2 — Client `openInFlight` lock & server single-flight order:**
   - `TicketDeckV4` guards `nextSample`/`start`/`openQuantity`/`OpenAgain` with `openInFlight`, disables `ConfirmQuantity`/`OpenAgain` while active, and reuses the same `requestId` for transient retries of the same intent.
   - `NetRouter` checks cached `requestId` replay and `profile.inFlight` (`BUSY`) before `checkMinInterval` on `OpenCase`/`OpenAgain`.

### Verification
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (`Compiled 86 scripts`, `1811 ms`)
- `rbx-headless --empty --jobs 2 Evidence/rc2a_*.luau Evidence/rc2b_*.luau`: **4/4 PASS** (`57 ms`)
  - Extended [rc2b_presenter_protocol_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2b_presenter_protocol_test.luau) (Tests 6–10) covering partial sell order/duplication + failing control, picker smaller qty vs `OpenAgain` shortfall, `ResetSettings` round-trip + validation + rejection rollback + stale error ignored, rapid double confirm / `BUSY` single-flight + retry `requestId` reuse, and monotonic `stateRev` across all mutating endpoints.

### Updated Studio Verification Additions (append to §4)
- **Partial sell:** Open qty `3`, sell `1` → verify stack displays **`2`** (never `1`), then sell remaining `2` → row removed.
- **OpenAgain shortfall → smaller qty:** Hold a receipt for qty `2` with only `2,500` Case-Bux; click `OPEN AGAIN` → picker opens; choose `1` and confirm → opens `×1` and debits `2,500` (cancel path retains old qty `2` receipt).
- **Settings reset:** Toggle a setting, reset its category and confirm reset all → verify server-synced reset with zero console errors.
- **Double-confirm guard:** Rapidly double-click `OPEN ×1` under latency → button disables while `OpenInFlight == true` and only one debit occurs.

## 6. v1.7.2 — single state stream
- **Base backup:** `Backups/Final v1.7.1 - verified before state stream.rbxlx` (`940834c0832d9b4c3993ca793fe6a547bce4905848a8f331d33b82ac1f59b9b4`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`8f379be7be8c915c66a2e3a5e9380a9f7d827728c73fa3b1c384c84b09305302`)
- **Diff:** [v1.7.1-to-v1.7.2-state stream.diff](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/v1.7.1-to-v1.7.2-state%20stream.diff) (`718` lines; CDATA-only XML patch)
- **Build script:** [build_rc2b_v172.py](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/build_rc2b_v172.py) (regenerated [place_sources.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/place_sources.luau))

### Rationale
Two review rounds showed that applying authoritative state from **both** RPC responses and `StateDelta` pushes under a global `stateRev` caused ordering bugs: rebirth snapshots were discarded when `applyServerDelta` advanced `serverStateRev` before forwarding to `applyServerSnapshot`, and an RPC at rev `N+1` arriving before a delta at rev `N` dropped the unrelated lock change. RemoteFunction and RemoteEvent channels are not mutually ordered.

### Protocol & Architecture
1. **Single authoritative stream (`StateDelta`):**
   - `Bootstrap` emits **every** state update—deltas, coalesced click flushes, settings rejection rollbacks, join snapshots, `RequestSnapshot` snapshots, and `RebirthCommit` snapshots—through one per-player ordered `sendStream(player, msg, kind)` function on `StateDelta` (`msgType = "delta" | "snapshot"`).
   - `streamRev[uid]` increments at **emit time** (contiguous `1, 2, 3, ...`), so click coalescing never produces false sequence gaps.
   - Pending clicks always flush through `sendStreamDirect` before any non-click emit (preserving v1.6.2 ordering).
   - `msgType` is kept distinct from `UpgradeService`'s `kind` field so upgrade deltas preserve `kind = "click" | "luck" | "speed" | "multi"`.
   - `StateSnapshot` RemoteEvent remains declared in `Protocol.ServerEvents` and wired to `applyStreamMessage` for compatibility, though the server emits snapshots on `StateDelta` only.
2. **UI-only RPC responses:**
   - `Bootstrap.stripUiResponse` strips all authoritative state (`balance`, `invRow`, `remainingQty`, `invVersion`, `quoteVersion`, `tickets`, `fraction`, `newLevel`, `snapshot`, `settings`, `q3`, `lastReceipt`, `equipped`) from every RemoteFunction return value.
   - RPCs return `{ ok, code, message, requestId, rev, data }` where `data` is UI-only (`receipt`/`reelStrip`, `stackId`/`soldQty`/`payout`, `kind`/`cost`/`costTix`, `quote`, `awardedWhole`/`awardedExact`/`rebirthCount`).
   - `TicketDeckV4` never calls `applyServerDelta`/`applyServerSnapshot` from RPC responses; UI waits on the stream with `waitForStateRev(res.rev)` (timeout fallback → `RequestSnapshot`).
3. **Strict client stream handler (`applyStreamMessage`):**
   - Duplicate/older `stateRev <= serverStateRev` ignored (both delta and snapshot).
   - Gap (`stateRev > serverStateRev + 1`, or delta before initial snapshot) skips the partial delta and fires rate-limited `RequestSnapshot` (`Protocol.SNAPSHOT_REQUEST_MIN_INTERVAL = 1.0s`).
   - `msgType == "snapshot"` with `stateRev > serverStateRev` replaces all state and sets `serverStateRev = msg.stateRev`.
   - Settings rejection error deltas carry authoritative `settings` + contiguous `stateRev` and roll back optimistic UI edits via the stream.
4. **RPC timeout helper (`invokeWithTimeout`):**
   - Every client `InvokeServer` call (`OpenCase`, `OpenAgain`, reward `Sell`, inventory `Sell`, `BuyUpgrade`, `BuyMultiOpen`, `RebirthQuote`, `RebirthCommit`) is wrapped in `invokeWithTimeout` (`Protocol.RPC_TIMEOUT_SECONDS = 12s`, `task.spawn` + `task.delay`).
   - On timeout: releases `openInFlight`/locks, shows `TIMEOUT` connection error toast (`"Connection timed out. Refreshing your state..."`), fires `RequestSnapshot`, and ignores any late RPC response for UI.

### Verification
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (`Compiled 86 scripts`, `1819 ms`)
- `rbx-headless --empty --jobs 2`: **5/5 PASS**
  - [rc2a_bootstrap_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_bootstrap_test.luau): **PASS** (`35 ms`) — single `StateDelta` stream snapshots, stripped UI-only RPC response, contiguous wire `stateRev`, `RequestSnapshot` rate limit.
  - [rc2a_pure_modules_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_pure_modules_test.luau): **PASS** (`18 ms`).
  - [rc2a_server_core_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2a_server_core_test.luau): **PASS** (`18 ms`).
  - [rc2b_presenter_protocol_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2b_presenter_protocol_test.luau): **PASS** (`18 ms`).
  - [rc2b_state_stream_test.luau](file://~/ROBLOX/Project%20Knowledge/20%20Proposals/Case%20Clicker%20-%20Final/Evidence/rc2b_state_stream_test.luau): **PASS** (`70 ms`) — delta-before-RPC & RPC-before-delta for `OpenCase`/`Sell`/`RebirthCommit`, `SetLock`+`BuyUpgrade` interleave, duplicate/gap → `RequestSnapshot`, suspended `InvokeServer` timeout + late response ignored, settings rejection rollback via stream, click flush contiguous `stateRev`, and failing controls reproducing all 4 old bugs.

### Updated Studio Test Script (v1.7.2)
1. **Boot / initial snapshot:** Play Solo with `ServerAuthority == true`. Confirm `ServerAuthorityActive == true`, initial wallet (`10,000` Case-Bux, `0` Tix), zero console errors.
2. **Click coalescing + upgrade interleave:** Click rapidly ~10×, immediately buy `Click` upgrade and toggle an item lock. Confirm HUD balance matches final clicks minus upgrade cost, upgrade level increments, and lock state stays toggled.
3. **Open / Partial Sell / Full Sell:** Open qty `3`, sell `1` → stack reads `2` (never `1`), sell `2` → row removed. Verify reward window opens smoothly with reel strip.
4. **OpenAgain shortfall:** Hold qty `2` receipt with `2,500` Case-Bux, tap `OPEN AGAIN` → picker opens; confirm `×1` debits `2,500`; cancel retains old qty `2` receipt.
5. **Settings rollback & reset:** Without Skip Animation pass, toggle `Skip Animation` → rolls back immediately to OFF with toast; reset category and confirm Reset All → zero errors.
6. **Rebirth snapshot:** Reach eligibility (or QA fixture) and confirm rebirth → wallet resets to `0`, unlocked stacks clear, locked/equipped stacks and Tix/Multi-Open remain, `RebirthCount` increments cleanly.
7. **Timeout recovery (simulated latency):** Temporarily delay server `OpenCase` response > 12 s → `OpenInFlight` clears, `TIMEOUT` toast appears, snapshot refreshes, and late response does not corrupt UI.


## v1.7.3 — Stream Fixes (Lost Reward, Resync Lock, Deferred Snapshot Retry & Cleanup)

- **Backup (v1.7.2):** `Backups/Final v1.7.2 - verified before stream fixes.rbxlx` (`8f379be7be8c915c66a2e3a5e9380a9f7d827728c73fa3b1c384c84b09305302`)
- **Canonical (v1.7.3):** `Studio Test Build/Case Clicker - Final.rbxlx` (`a2d2091706ce21418f75e2a64eab7eb5cfcded1e1277a672541a56b71327b8b0`)
- **Builder:** `Evidence/build_rc2b_v173.py` (CDATA-only; regenerated `Evidence/place_sources.luau`, 30 modules/scripts)
- **Diff:** `Evidence/v1.7.2-to-v1.7.3-stream fixes.diff` (473 lines)

### Changes
1. **P1 — Stream-carried open receipt & timeout recovery:**
   - `EconomyService:openCase` / `openAgain` accept `requestId` (passed by `NetRouter`) and populate `profile.lastReceipt` with `{id, requestId, caseId, qty, cost, item, reelStrip}`.
   - `Bootstrap` `sendStreamDirect` attaches `rev = nextRev` onto emitted `lastReceipt`.
   - `TicketDeckV4` tracks `lastPresentedReceiptId` (monotonic, once-only), `pendingOpenRequestId`, and `pendingOpenAbandoned`. Stream deltas/snapshots matching an abandoned/timed-out `pendingOpenRequestId` present the reward window directly (skip animation). Initial join snapshot advances `lastPresentedReceiptId` without popping old history.
2. **P1 — Hold `openInFlight` through `waitForStateRev` & handle failure:**
   - `nextSample` keeps `openInFlight = true` until `waitForStateRev` finishes.
   - On RPC `TIMEOUT` or `waitForStateRev` failure: does not proceed with presentation, sets `pendingOpenAbandoned = true` and `resyncLocked = true`, shows `TIMEOUT`/resync toast, requests a snapshot, and keeps locks held until the recovery snapshot arrives (blocking overlapping opens).
3. **P2 — Coalesced deferred snapshot retry (client + server):**
   - Client `requestSnapshot` coalesces and schedules one `task.delay` retry when throttled; cleared when a newer snapshot arrives.
   - Server `Bootstrap` `RequestSnapshot` throttle coalesces and queues one deferred snapshot per player instead of silently dropping; cleared on snapshot emit or player leave.
4. **Cleanup:**
   - Removed obsolete `StateSnapshot` from `Protocol.ServerEvents`.
   - Removed obsolete `NetRE.StateSnapshot` listener and dead `applyServerSnapshot` / `applyServerDelta` declarations and aliases in `TicketDeckV4`.

### Verification (Headless, offline)
- `rbx-headless -p /tmp/cc-rc2b-v173/Case Clicker - Final.rbxlx --check`: **PASS** (compiled 86 scripts, `1729 ms`).
- `rbx-headless --empty --jobs 2` (`rc2a_*` + `rc2b_*`): **5/5 PASS** (`149 ms`), including v1.7.3 tests for delta-first + RPC >12 s late, RPC ok with delta+snapshot withheld, two gaps within 1 s then idle (client retry + server deferred queue), duplicate receipt rejection, `StateSnapshot` removal, and failing controls for all 3 old bugs.


## v1.7.4 — events-only intents

- **Backup (v1.7.3):** `Backups/Final v1.7.3 - verified before events-only.rbxlx` (`a2d2091706ce21418f75e2a64eab7eb5cfcded1e1277a672541a56b71327b8b0`)
- **Canonical (v1.7.4):** `Studio Test Build/Case Clicker - Final.rbxlx` (`c374db9a64dc374b741557f3da7ffe18dbcc43905e2793a36ea36493c7b3c98e`)
- **Builder:** `Evidence/build_rc2b_v174.py` (CDATA-only; regenerated `Evidence/place_sources.luau`, 30 modules/scripts)
- **Diff:** `Evidence/v1.7.3-to-v1.7.4-events only.diff`

### Protocol Table (Events-Only, zero RemoteFunctions)

| Intent (`ClientEvents`) | Direction | Payload | Server Reply (`StateDelta` stream) |
|---|---|---|---|
| `Click` | C→S `FireServer` | `{ clientSeq?, boost?, requestId? }` | Coalesced balance/charges delta (≤10 Hz); throttled `error`+`ack` on failure |
| `OpenCase` | C→S `FireServer` | `{ caseId, qty, requestId }` | Delta + `ack { requestId, endpoint, ok, code, message, receipt?, reelStrip? }` |
| `OpenAgain` | C→S `FireServer` | `{ requestId }` | Delta + `ack { requestId, endpoint, ok, code, message, receipt?, reelStrip? }` |
| `Sell` | C→S `FireServer` | `{ stackId, qty?, quoteVersion, requestId }` | Delta + `ack { ..., data: { stackId, soldQty, payout } }` |
| `SetLock` | C→S `FireServer` | `{ stackId, locked, requestId? }` | Delta + `ack` |
| `Equip` | C→S `FireServer` | `{ stackId, requestId? }` | Delta + `ack` |
| `Unequip` | C→S `FireServer` | `{ stackId?, requestId? }` | Delta + `ack` |
| `BuyUpgrade` | C→S `FireServer` | `{ kind, requestId }` | Delta + `ack { ..., data: { kind, newLevel, cost } }` |
| `BuyMultiOpen` | C→S `FireServer` | `{ requestId }` | Delta + `ack { ..., data: { kind, newLevel, costTix } }` |
| `RebirthQuote` | C→S `FireServer` | `{ requestId? }` | Stream `ack { ..., quote }` |
| `RebirthCommit` | C→S `FireServer` | `{ quoteVersion, requestId }` | `msgType="snapshot"` + `ack { ..., data: { awardedWhole, awardedExact, rebirthCount } }` |
| `SetSetting` | C→S `FireServer` | `{ key, value, requestId? }` | Delta + `ack` (on error: includes authoritative `settings` rollback) |
| `ResetSettings` | C→S `FireServer` | `{ category, confirmed?, requestId? }` | Delta + `ack` (on error: includes authoritative `settings` rollback) |
| `RequestSnapshot` | C→S `FireServer` | `{ requestId? }` | Throttled (1 s) + 1 deferred `msgType="snapshot"` incl. `lastReceipt` & `processedRequestIds` |

### Key Changes
1. **Removed RPC/stream seam:** `Protocol.RemoteFunctions = {}`. Client removes `NetRF`, `InvokeServer`, `invokeWithTimeout`, and `waitForStateRev`; `Bootstrap` removes all `OnServerInvoke` handlers and `stripUiResponse`.
2. **Exactly-once stream presentation:** `seenReceiptIds` and bounded `seenAckRequestIds` guarantee only `StateDelta` presents rewards and duplicate acks/receipts never re-present (while still unlocking replayed `DUPLICATE_IGNORED` requestIds).
3. **12 s watchdog, backoff & 30 s Retry UI:** Pending intents time out at 12 s → existing toast + keep locks + immediate `RequestSnapshot` + backoff retries (2 s, 4 s, 8 s, cap 10 s). After 30 s with no snapshot, shows the **Reconnecting… Retry** button (`ReconnectRetryVisible == true`) in the existing toast style.
4. **Snapshot resolution & full unlock:** `PlayerDataService:snapshot` includes `processedRequestIds`. Snapshot arrival clears retry loop, hides Retry, presents unseen `lastReceipt` once, resolves processed intents silently, rejects unprocessed intents as `NOT_PROCESSED` ("Not processed, try again."), and releases all locks.
5. **Lint & scoping fixes:** Moved `INSTANT_PITCHES` / `instantCue` above `applyOpenReceipt` and eliminated out-of-scope references (`instant`, `highestUnit`, `refreshQuantity`, `up`).

### Verification (Headless, offline)
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (compiled 86 scripts, `1716 ms`).
- `luau-lsp analyze` lint gate (non-Roblox `Unknown global`): **v1.7.3 baseline 10** (`instantCue`: 1, `instant`: 1, `up`: 6, `refreshQuantity`: 2) → **v1.7.4 final 0** (`total 677 → 678`, delta only Roblox globals from reconnect UI/backoff).
- `rbx-headless --empty --jobs 2` (`rc1_instantcue_test`, `rc2a_*`, `rc2b_*`): **6/6 PASS** (all intents acked via stream, open once, duplicate ack/receipt ignored, 12 s timeout + backoff + 30 s Retry + unlock, snapshot resolution, rebirth quote→commit, failing controls for nil `instantCue`, permanent lock, and double presentation).

### Refreshed Studio Test Script (v1.7.4)
1. **Boot & remotes check:** Play Solo with `ServerAuthority == true`. Confirm `ReplicatedStorage/Remotes` has 14 `ClientEvents` + `StateDelta` and **zero** `RemoteFunctions`; `ServerAuthorityActive == true`; wallet `10,000` Case-Bux / `0` Tix; zero console errors.
2. **Clicks + upgrade + lock:** Click rapidly ~10×, immediately buy `Click` upgrade and toggle lock. Verify HUD matches final clicks minus upgrade cost and lock persists.
3. **Open / Sell / OpenAgain:** Open qty `3`, confirm single reel+reward presentation (no double pop), sell `1` → `2`, sell `2` → removed. On qty `2` receipt with `2,500` Case-Bux, tap `OPEN AGAIN` → picker opens.
4. **Settings rollback & Rebirth:** Toggle `Skip Animation` without pass → rolls back with toast; confirm Rebirth quote loads and ineligible commit rejects with message; eligible rebirth resets wallet/unlocked stacks and keeps locked/equipped + Tix.
5. **Latency / reconnect:** Simulate dropped server replies → after 12 s toast appears and `RequestSnapshot` retries with backoff; after ~30 s **Reconnecting… Retry** button appears; clicking Retry / restoring server delivers snapshot, clears locks, and presents any unseen receipt once.

---

## v1.7.5 — Review Fixes (RebirthCommit Ack Ordering, Receipt Watermark, Exact 30 s Retry Deadline)

- **Source backup:** `Backups/Final v1.7.4 - verified before fixes.rbxlx` (`c374db9a64dc374b741557f3da7ffe18dbcc43905e2793a36ea36493c7b3c98e`)
- **Canonical output:** `Studio Test Build/Case Clicker - Final.rbxlx` (`eec4436b1987054470b62c41ca5216d0c7c1f33d79b2f2c548db28edd7f83873`)
- **Patch script:** `Evidence/build_rc2b_v175.py` (CDATA-only; regenerates `Evidence/place_sources.luau`)
- **Diff:** `Evidence/v1.7.4-to-v1.7.5-fixes.diff` (133 lines)

### Fixes
1. **P1 — Successful `RebirthCommit` reported as `NOT_PROCESSED` / reward lost:**
   - **Server (`NetRouter.luau`):** Records `payload.requestId` via `PlayerDataService:recordRequest` *before* calling `PlayerDataService:snapshot(profile)` so the snapshot attached to the `RebirthCommit` ack always contains the committing `requestId` in `processedRequestIds`; updates the cached request entry's `response` to the final result.
   - **Client (`TicketDeckV4`):** In `applyStreamMessage` for snapshots, calls `handleStreamAck(msg.ack)` *before* `resolvePendingOnSnapshot(msg)` so the attached ack resolves its pending intent with full reward `data` (`awardedWhole`, `awardedExact`, `rebirthCount`) while `resolvePendingOnSnapshot` only handles remaining pending intents. `applySnapshotBody` skips presenting `snap.lastReceipt` when `snap.ack.receipt` carries the same receipt `id` so the ack presents it once with its `reelStrip`.
2. **P2 — Unbounded `seenReceiptIds` removed:** Replaced all `seenReceiptIds` checks/writes with the monotonic `lastPresentedReceiptId` watermark (`O(1)` memory).
3. **P2 — Exact 30 s Retry deadline:** Scheduled a separate token-guarded `task.delay(retryAfter, ...)` in `startSnapshotRetryLoop` independent of the `2, 4, 8, 10 s` backoff chain so **Reconnecting… Retry** appears at exact `30.0 s` (not `34 s`), and is cleanly cancelled on recovery via `stopSnapshotRetryLoop` (`resyncLoopActive = false`, `resyncLoopToken += 1`).

### Verification (Headless, offline)
- `rbx-headless -p "Studio Test Build/Case Clicker - Final.rbxlx" --check`: **PASS** (compiled 86 scripts, `1772 ms`).
- `rbx-headless --empty --jobs 2`: **6/6 PASS** (`rc1_instantcue_test`, `rc2a_pure_modules_test`, `rc2a_server_core_test`, `rc2a_bootstrap_test`, `rc2b_presenter_protocol_test`, `rc2b_state_stream_test`).
  - Added Test 7 (`RebirthCommit` server records `requestId` before snapshot, client ack-first presents reward once with zero `NOT_PROCESSED`, unrelated missing intent still reports `NOT_PROCESSED`).
  - Added Test 8 (500 sequential receipts, duplicate/older rejected via monotonic watermark, `seenReceiptIds == nil`).
  - Updated Test 4 & added Test 9 (fake clock asserts `Retry` hidden at `29.99 s`, visible at exact `30.0 s`, and cancelled on recovery).
- `luau-lsp analyze` lint gate (non-Roblox `Unknown global` vs v1.7.4): **0 new non-Roblox globals** (`TicketDeckV4`: `664 → 665`, delta `{'task': 1}`; `NetRouter`: `0 → 0`).
